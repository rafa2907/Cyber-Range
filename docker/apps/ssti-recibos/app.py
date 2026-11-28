from flask import Flask, request, render_template_string

app = Flask(__name__)
app.config["RCR_VERIFICACION"] = "RCR-AUDIT-03B-6102"
app.config["RUTA_NOTA"] = "/app/nota_plantilla.conf"

BASE_HTML = """<!DOCTYPE html>
<html lang="es">
<head>
  <meta charset="UTF-8">
  <title>RCR — Emisión de Comprobantes de Cámara</title>
  <style>
    * { box-sizing: border-box; margin: 0; padding: 0; }
    body { background: #ffffff; color: #0a0a0a; font-family: "Helvetica Neue", Helvetica, Inter, Arial, sans-serif; }
    .topbar {
      display: grid; grid-template-columns: 120px 1fr 180px;
      border-bottom: 1px solid #0a0a0a; height: 52px;
      font-size: 11px; letter-spacing: 0.16em; text-transform: uppercase;
    }
    .topbar > div { display: flex; align-items: center; padding: 0 22px; }
    .topbar .brand { font-weight: 700; border-right: 1px solid #0a0a0a; justify-content: center; }
    .topbar .meta { border-left: 1px solid #0a0a0a; justify-content: center; color: #525252; }
    .wrap { max-width: 820px; margin: 72px auto; padding: 0 28px; }
    .kicker { font-size: 11px; letter-spacing: 0.2em; text-transform: uppercase; color: #737373; margin-bottom: 14px; }
    h1 { font-size: 36px; font-weight: 700; letter-spacing: -0.03em; margin-bottom: 14px; }
    p.lead { font-size: 14px; color: #525252; line-height: 1.6; margin-bottom: 36px; max-width: 560px; }
    form { display: grid; grid-template-columns: 1fr auto; border: 1px solid #0a0a0a; }
    input[type=text] { border: none; padding: 16px 18px; font-size: 14px; outline: none; }
    button { border: none; border-left: 1px solid #0a0a0a; background: #0a0a0a; color: #fff; padding: 0 28px; font-size: 11px; letter-spacing: 0.18em; text-transform: uppercase; cursor: pointer; }
    .preview { margin-top: 36px; border: 1px solid #0a0a0a; padding: 28px; background: #fafafa; }
    .preview-label { font-size: 10px; letter-spacing: 0.18em; text-transform: uppercase; color: #737373; margin-bottom: 14px; }
    .preview-body { font-family: ui-monospace, SFMono-Regular, Menlo, monospace; font-size: 13px; line-height: 1.7; }
  </style>
</head>
<body>
  <header class="topbar">
    <div class="brand">RCR</div>
    <div>Emisión de Acuses Interbancarios</div>
    <div class="meta">Motor Jinja2</div>
  </header>
  <main class="wrap">
    <div class="kicker">Liquidación Mayorista &middot; Plantillas</div>
    <h1>Vista Previa de Concepto</h1>
    <p class="lead">Ingrese la glosa o referencia interbancaria para previsualizar el folio de liquidación antes de su registro definitivo.</p>
    <form method="GET" action="/">
      <input type="text" name="concepto" placeholder="LIQ-2026-MADRID-04" value="{{ raw_input }}">
      <button type="submit">Previsualizar</button>
    </form>
    {% if rendered %}
    <div class="preview">
      <div class="preview-label">Acuse generado</div>
      <div class="preview-body">Folio RCR // Concepto: __CONCEPTO_PLACEHOLDER__</div>
    </div>
    {% endif %}
  </main>
</body>
</html>
"""

@app.route("/")
def index():
    concepto = request.args.get("concepto", "")
    if not concepto:
        return render_template_string(BASE_HTML, raw_input="", rendered=False)
    # CWE-1336 / CWE-94: interpolacion directa de la entrada en la plantilla antes de renderizar
    plantilla_dinamica = BASE_HTML.replace("__CONCEPTO_PLACEHOLDER__", concepto)
    return render_template_string(plantilla_dinamica, raw_input=concepto, rendered=True)

if __name__ == "__main__":
    app.run(host="0.0.0.0", port=8080)
