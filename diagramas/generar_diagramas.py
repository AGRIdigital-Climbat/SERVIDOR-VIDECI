#!/usr/bin/env python3
"""
Genera diagramas ER y diccionario de datos de db_sinagersat.

Salidas (en este mismo directorio):
  - er_<esquema>.mmd        diagrama Mermaid (pegar en mermaid.live / VS Code)
  - er_<esquema>.dot/.svg   diagrama Graphviz (abrir el .svg en el navegador)
  - er_<esquema>.md         diagrama + tablas en Markdown (GitHub/VS Code)
  - esquemas.svg            mapa de relaciones entre esquemas
  - diccionario_<esq>.md    todas las columnas de cada tabla
  - index.html              visor interactivo con pestañas por esquema

Uso:
  /proyectos/SINAGERSAT/venv/bin/python generar_diagramas.py
"""
import os
import re
import subprocess
import sys
from collections import defaultdict

import psycopg2

HERE = os.path.dirname(os.path.abspath(__file__))
ENV_FILE = "/proyectos/SINAGERSAT/.env"

SCHEMA_COLORS = {
    "shared": "#2e7d32",
    "usuarios": "#6a1b9a",
    "edan": "#c62828",
    "rida": "#ef6c00",
    "sinb": "#0277bd",
    "rea": "#ad1457",
    "repositorio": "#4e342e",
    "motor_ia": "#00695c",
    "public": "#546e7a",
}


def db_url():
    url = os.environ.get("DATABASE_URL")
    if not url and os.path.exists(ENV_FILE):
        with open(ENV_FILE) as fh:
            for line in fh:
                if line.startswith("DATABASE_URL="):
                    url = line.split("=", 1)[1].strip()
                    break
    if not url:
        sys.exit("No se encontró DATABASE_URL en el entorno ni en " + ENV_FILE)
    return url


def load_schema(conn):
    cur = conn.cursor()

    cur.execute("""
        SELECT n.nspname, c.relname
        FROM pg_class c JOIN pg_namespace n ON n.oid = c.relnamespace
        WHERE c.relkind = 'r'
          AND n.nspname NOT IN ('pg_catalog', 'information_schema')
        ORDER BY n.nspname, c.relname
    """)
    tables = defaultdict(list)
    for schema, table in cur.fetchall():
        tables[schema].append(table)

    cur.execute("""
        SELECT n.nspname, c.relname, a.attname,
               format_type(a.atttypid, a.atttypmod),
               a.attnotnull,
               pg_get_expr(d.adbin, d.adrelid),
               a.attnum,
               COALESCE(pk.is_pk, false) AS is_pk,
               COALESCE(fk.is_fk, false) AS is_fk
        FROM pg_attribute a
        JOIN pg_class c ON c.oid = a.attrelid
        JOIN pg_namespace n ON n.oid = c.relnamespace
        LEFT JOIN pg_attrdef d ON d.adrelid = a.attrelid AND d.adnum = a.attnum
        LEFT JOIN (
            SELECT conrelid, unnest(conkey) AS attnum, true AS is_pk
            FROM pg_constraint WHERE contype = 'p'
        ) pk ON pk.conrelid = a.attrelid AND pk.attnum = a.attnum
        LEFT JOIN (
            SELECT conrelid, unnest(conkey) AS attnum, true AS is_fk
            FROM pg_constraint WHERE contype = 'f'
        ) fk ON fk.conrelid = a.attrelid AND fk.attnum = a.attnum
        WHERE c.relkind = 'r' AND a.attnum > 0 AND NOT a.attisdropped
          AND n.nspname NOT IN ('pg_catalog', 'information_schema')
        ORDER BY n.nspname, c.relname, a.attnum
    """)
    columns = defaultdict(lambda: defaultdict(list))
    for schema, table, col, ctype, notnull, default, _num, is_pk, is_fk in cur.fetchall():
        columns[schema][table].append({
            "name": col,
            "type": ctype,
            "notnull": notnull,
            "default": default,
            "pk": is_pk,
            "fk": is_fk,
        })

    cur.execute("""
        SELECT sn.nspname AS src_schema, sc.relname AS src_table,
               tn.nspname AS dst_schema, tc.relname AS dst_table,
               con.conname,
               (SELECT string_agg(a.attname, ',' ORDER BY k.ord)
                  FROM unnest(con.conkey) WITH ORDINALITY k(attnum, ord)
                  JOIN pg_attribute a ON a.attrelid = con.conrelid AND a.attnum = k.attnum
               ) AS src_cols,
               (SELECT string_agg(a.attname, ',' ORDER BY k.ord)
                  FROM unnest(con.confkey) WITH ORDINALITY k(attnum, ord)
                  JOIN pg_attribute a ON a.attrelid = con.confrelid AND a.attnum = k.attnum
               ) AS dst_cols
        FROM pg_constraint con
        JOIN pg_class sc ON sc.oid = con.conrelid
        JOIN pg_namespace sn ON sn.oid = sc.relnamespace
        JOIN pg_class tc ON tc.oid = con.confrelid
        JOIN pg_namespace tn ON tn.oid = tc.relnamespace
        WHERE con.contype = 'f'
        ORDER BY 1, 2, 3, 4
    """)
    fks = [{
        "src_schema": r[0], "src_table": r[1],
        "dst_schema": r[2], "dst_table": r[3],
        "name": r[4], "src_cols": r[5], "dst_cols": r[6],
    } for r in cur.fetchall()]
    cur.close()
    return tables, columns, fks


def short_type(t):
    return re.sub(r"\(.*\)", "", t).strip()


def esc_html(s):
    return (str(s).replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;"))


def esc_dot(s):
    return str(s).replace("\\", "\\\\").replace('"', '\\"')


def node_id(schema, table):
    return f"{schema}__{table}"


def outgoing_fks(schema, fks):
    return [fk for fk in fks if fk["src_schema"] == schema]


def external_stubs(schema, fks, columns):
    """Tablas de otros esquemas referenciadas por FKs salientes."""
    stubs = set()
    for fk in outgoing_fks(schema, fks):
        if fk["dst_schema"] != schema:
            stubs.add((fk["dst_schema"], fk["dst_table"]))
    return sorted(stubs)


def mermaid_schema(schema, tables, columns, fks):
    out = ["erDiagram"]
    for table in tables:
        out.append(f"  {node_id(schema, table)} {{")
        for col in columns[schema][table]:
            if not (col["pk"] or col["fk"]):
                continue
            key = " PK" if col["pk"] else " FK"
            out.append(f"    {short_type(col['type'])} {col['name']}{key}")
        out.append("  }")
    for es, et in external_stubs(schema, fks, columns):
        out.append(f"  {node_id(es, et)} {{")
        for col in columns[es][et]:
            if col["pk"]:
                out.append(f"    {short_type(col['type'])} {col['name']} PK")
        out.append("  }")
    for fk in outgoing_fks(schema, fks):
        src = node_id(fk["src_schema"], fk["src_table"])
        dst = node_id(fk["dst_schema"], fk["dst_table"])
        out.append(f'  {src} }}o--|| {dst} : "{fk["src_cols"]}"')
    return "\n".join(out)


def dot_schema(schema, tables, columns, fks):
    color = SCHEMA_COLORS.get(schema, "#455a64")
    lines = [
        "digraph G {",
        '  graph [rankdir=LR, fontname="Helvetica", fontsize=12, nodesep=0.35, ranksep=0.9,',
        '         bgcolor="white", pad=0.3, label="Esquema ' + esc_dot(schema) + '", labelloc=t, fontsize=22];',
        '  node [shape=plaintext, fontname="Helvetica", fontsize=10];',
        '  edge [color="#78909c", arrowsize=0.7, fontname="Helvetica", fontsize=8];',
    ]

    def add_node(sch, table, bg, external=False):
        rows = []
        for col in columns[sch][table]:
            if not (col["pk"] or col["fk"]):
                continue
            mark = " (PK)" if col["pk"] else " (FK)"
            rows.append(
                '<TR><TD ALIGN="LEFT">' + esc_html(col["name"]) +
                ' : ' + esc_html(short_type(col["type"])) + mark + "</TD></TR>"
            )
        extra = len(columns[sch][table]) - len(rows)
        if extra > 0:
            rows.append('<TR><TD ALIGN="LEFT"><I>+' + str(extra) + " columnas</I></TD></TR>")
        title = (f"{sch}.{table}" if external else table)
        if external:
            title += " (externo)"
        label = (
            '<<TABLE BORDER="0" CELLBORDER="1" CELLSPACING="0" CELLPADDING="3">'
            '<TR><TD BGCOLOR="' + bg + '"><FONT COLOR="white"><B>' +
            esc_html(title) + "</B></FONT></TD></TR>" + "".join(rows) + "</TABLE>>"
        )
        lines.append(f'  "{node_id(sch, table)}" [label={label}];')

    for table in tables:
        add_node(schema, table, color)
    for es, et in external_stubs(schema, fks, columns):
        add_node(es, et, "#90a4ae", external=True)

    for fk in outgoing_fks(schema, fks):
        src = node_id(fk["src_schema"], fk["src_table"])
        dst = node_id(fk["dst_schema"], fk["dst_table"])
        style = ", style=dashed" if fk["dst_schema"] != schema else ""
        lines.append(f'  "{src}" -> "{dst}" [label="{esc_dot(fk["src_cols"])}"{style}];')
    lines.append("}")
    return "\n".join(lines)


def dot_overview(tables, fks):
    color = SCHEMA_COLORS
    counts = defaultdict(int)
    for s, ts in tables.items():
        counts[s] = len(ts)
    edges = defaultdict(int)
    for fk in fks:
        edges[(fk["src_schema"], fk["dst_schema"])] += 1
    lines = [
        "digraph G {",
        '  graph [rankdir=LR, fontname="Helvetica", nodesep=0.8, ranksep=1.2, pad=0.4,',
        '         label="db_sinagersat — relaciones entre esquemas", labelloc=t, fontsize=22, bgcolor="white"];',
        '  node [shape=box, style="rounded,filled", fontname="Helvetica", fontsize=13, fontcolor="white", penwidth=0];',
        '  edge [fontname="Helvetica", fontsize=9, color="#78909c"];',
    ]
    for s in sorted(tables):
        lines.append(
            f'  "{s}" [label="{s}\\n{counts[s]} tablas", fillcolor="{color.get(s, "#455a64")}"];'
        )
    for (a, b), n in sorted(edges.items()):
        if a == b:
            lines.append(f'  "{a}" -> "{a}" [label="{n} FK", style=dashed];')
        else:
            lines.append(f'  "{a}" -> "{b}" [label="{n} FK"];')
    lines.append("}")
    return "\n".join(lines)


def markdown_schema(schema, tables, columns, fks, mermaid):
    out = [f"# Esquema `{schema}`", "", f"{len(tables)} tablas.", "",
           "```mermaid", mermaid, "```", "", "## Tablas", "",
           "| Tabla | Columnas | PK | FK |", "|---|---|---|---|"]
    fk_count = defaultdict(int)
    for fk in fks:
        fk_count[(fk["src_schema"], fk["src_table"])] += 1
    for t in tables:
        cols = columns[schema][t]
        pk = ", ".join(c["name"] for c in cols if c["pk"]) or "—"
        out.append(f"| `{t}` | {len(cols)} | {pk} | {fk_count[(schema, t)]} |")
    out.append("")
    out.append("> Diagrama generado desde la BD en vivo. Los nodos muestran solo PK/FK;")
    out.append("> el detalle completo está en `diccionario_" + schema + ".md`.")
    return "\n".join(out)


def data_dictionary(schema, tables, columns):
    out = [f"# Diccionario de datos — `{schema}`", ""]
    for t in tables:
        out.append(f"## `{schema}.{t}`")
        out.append("")
        out.append("| # | Columna | Tipo | Nulo | Default | PK | FK |")
        out.append("|---|---|---|---|---|---|---|")
        for i, c in enumerate(columns[schema][t], 1):
            default = (c["default"] or "").replace("|", "\\|")
            if len(default) > 40:
                default = default[:37] + "..."
            out.append(
                f"| {i} | `{c['name']}` | `{c['type']}` | "
                f"{'NO' if c['notnull'] else 'sí'} | {default} | "
                f"{'✔' if c['pk'] else ''} | {'✔' if c['fk'] else ''} |"
            )
        out.append("")
    return "\n".join(out)


def main():
    conn = psycopg2.connect(db_url())
    tables, columns, fks = load_schema(conn)
    conn.close()

    schemas = sorted(tables)
    mmd = {}
    for schema in schemas:
        m = mermaid_schema(schema, tables[schema], columns, fks)
        mmd[schema] = m
        with open(os.path.join(HERE, f"er_{schema}.mmd"), "w") as fh:
            fh.write(m + "\n")

        dot = dot_schema(schema, tables[schema], columns, fks)
        dot_path = os.path.join(HERE, f"er_{schema}.dot")
        with open(dot_path, "w") as fh:
            fh.write(dot + "\n")
        subprocess.run(["dot", "-Tsvg", dot_path, "-o",
                        os.path.join(HERE, f"er_{schema}.svg")], check=True)

        with open(os.path.join(HERE, f"er_{schema}.md"), "w") as fh:
            fh.write(markdown_schema(schema, tables[schema], columns, fks, m) + "\n")

        with open(os.path.join(HERE, f"diccionario_{schema}.md"), "w") as fh:
            fh.write(data_dictionary(schema, tables[schema], columns) + "\n")

    ov = dot_overview(tables, fks)
    ov_dot = os.path.join(HERE, "esquemas.dot")
    with open(ov_dot, "w") as fh:
        fh.write(ov + "\n")
    subprocess.run(["dot", "-Tsvg", ov_dot, "-o",
                    os.path.join(HERE, "esquemas.svg")], check=True)

    write_index(schemas, tables, columns, fks, mmd)

    total = sum(len(t) for t in tables.values())
    print(f"OK: {len(schemas)} esquemas, {total} tablas, {len(fks)} FKs")
    print("Generado en:", HERE)


def write_index(schemas, tables, columns, fks, mmd):
    counts = {s: len(tables[s]) for s in schemas}
    total_tables = sum(counts.values())

    options = "\n".join(
        f'<option value="{s}">{s} ({counts[s]})</option>' for s in schemas
    )
    blocks = []
    for s in schemas:
        blocks.append(
            f'<section class="panel" id="panel-{s}" hidden>\n'
            f'<h2>{s} <span class="muted">— {counts[s]} tablas</span></h2>\n'
            f'<pre class="mermaid">\n{mmd[s]}\n</pre>\n'
            f'<p class="muted">Detalle completo: <code>diccionario_{s}.md</code></p>\n'
            f'</section>'
        )

    html = f"""<!doctype html>
<html lang="es">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Diagramas — db_sinagersat</title>
<style>
  :root {{ color-scheme: light; }}
  * {{ box-sizing: border-box; }}
  body {{ margin:0; font-family: -apple-system, "Segoe UI", Roboto, Helvetica, Arial, sans-serif;
         background:#f5f7fa; color:#1f2933; }}
  header {{ background:#1f4e79; color:#fff; padding:14px 20px; }}
  header h1 {{ margin:0; font-size:18px; font-weight:600; }}
  header p {{ margin:4px 0 0; font-size:13px; opacity:.85; }}
  .bar {{ display:flex; gap:12px; align-items:center; padding:12px 20px;
          background:#fff; border-bottom:1px solid #dbe3ea; position:sticky; top:0; z-index:5; }}
  select {{ padding:8px 10px; font-size:14px; border:1px solid #b8c4cf; border-radius:6px; background:#fff; }}
  .hint {{ font-size:12px; color:#5b6b7a; }}
  main {{ padding:16px 20px 60px; overflow:auto; }}
  .panel {{ background:#fff; border:1px solid #dbe3ea; border-radius:10px; padding:16px; }}
  h2 {{ margin:0 0 12px; font-size:16px; }}
  .muted {{ color:#6b7c8c; font-weight:400; font-size:13px; }}
  .mermaid {{ margin:0; overflow:auto; text-align:center; }}
  .mermaid svg {{ max-width:none !important; height:auto; }}
  code {{ background:#eef2f6; padding:1px 5px; border-radius:4px; font-size:12px; }}
</style>
</head>
<body>
<header>
  <h1>Diagramas de base de datos — db_sinagersat</h1>
  <p>{len(schemas)} esquemas · {total_tables} tablas · {len(fks)} claves foráneas · generado desde PostgreSQL 16</p>
</header>
<div class="bar">
  <label for="sel"><strong>Esquema:</strong></label>
  <select id="sel">{options}</select>
  <span class="hint">Rueda del ratón = zoom · arrastra para mover</span>
</div>
<main>
  {''.join(blocks)}
</main>
<script type="module">
  import mermaid from "https://cdn.jsdelivr.net/npm/mermaid@11/dist/mermaid.esm.min.mjs";
  mermaid.initialize({{ startOnLoad: false, er: {{ layoutDirection: "TB", useMaxWidth: false }} }});
  const sel = document.getElementById("sel");
  async function show(schema) {{
    document.querySelectorAll(".panel").forEach(p => p.hidden = true);
    const panel = document.getElementById("panel-" + schema);
    panel.hidden = false;
    const pre = panel.querySelector("pre.mermaid");
    if (!pre.dataset.done) {{
      const {{ svg }} = await mermaid.render("m-" + schema, pre.textContent.trim());
      pre.innerHTML = svg;
      pre.dataset.done = "1";
    }}
  }}
  sel.addEventListener("change", () => show(sel.value));
  show(sel.value);
</script>
</body>
</html>
"""
    with open(os.path.join(HERE, "index.html"), "w") as fh:
        fh.write(html)


if __name__ == "__main__":
    main()
