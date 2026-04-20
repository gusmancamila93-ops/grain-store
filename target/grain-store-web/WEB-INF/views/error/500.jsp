<%@ page contentType="text/html;charset=UTF-8" isErrorPage="true" %>
<!DOCTYPE html><html lang="es"><head><meta charset="UTF-8">
<title>Error del servidor</title>
<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" rel="stylesheet">
<style>
:root{--orange:#e59442;--mint:#cfeedd;}
body{font-family:'Montserrat',sans-serif;background:var(--mint);display:flex;align-items:center;justify-content:center;min-height:100vh;margin:0;}
.box{text-align:center;padding:40px;background:#fff;border-radius:20px;box-shadow:0 8px 32px rgba(0,0,0,.1);max-width:440px;}
.icon{font-size:64px;margin-bottom:16px;}
h1{font-size:26px;font-weight:900;color:var(--orange);}
p{color:#888;font-size:14px;margin:10px 0 24px;line-height:1.6;}
.actions{display:flex;gap:10px;justify-content:center;flex-wrap:wrap;}
a{display:inline-flex;align-items:center;gap:8px;background:var(--orange);color:#fff;padding:10px 24px;border-radius:30px;text-decoration:none;font-weight:700;font-size:13px;}
a.sec{background:transparent;color:var(--orange);border:2px solid var(--orange);}
</style></head><body>
<div class="box">
  <div class="icon">⚙️</div>
  <h1>Error del servidor</h1>
  <p>Ocurrió un problema interno. Esto puede deberse a un error de conexión con la base de datos u otro problema técnico.</p>
  <div class="actions">
    <a href="javascript:history.back()"><i class="fa-solid fa-arrow-left"></i> Volver</a>
    <a class="sec" href="javascript:location.reload()"><i class="fa-solid fa-rotate-right"></i> Reintentar</a>
  </div>
</div>
</body></html>
