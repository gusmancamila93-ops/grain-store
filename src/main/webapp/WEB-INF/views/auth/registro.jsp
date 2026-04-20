<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Grain Store - Registro</title>
<link rel="icon" type="image/png" href="https://res.cloudinary.com/djuxw5hyd/image/upload/v1761330177/favicon_registrar_usuario_mhcucz.jpg"/>
<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;600;700;800&family=Oswald:wght@500;700&display=swap" rel="stylesheet">
<style>
:root{--mint:#cfeedd;--lilac:#b19cd9;--orange:#e59442;--black:#0b0b0b;--white:#ffffff;--error:#d32f2f;}
[data-theme="dark"]{--mint:#0f1419;--lilac:#1a1625;--orange:#ff9f43;--black:#e8e6e3;--white:#1e1e1e;--error:#ff6b6b;}
*{box-sizing:border-box;}
html,body{min-height:100%;margin:0;overflow-y:auto;font-family:'Montserrat',sans-serif;background:var(--mint);padding:0 0 40px;transition:background .3s;}
::-webkit-scrollbar{width:8px;}::-webkit-scrollbar-track{background:var(--mint);}::-webkit-scrollbar-thumb{background:var(--orange);border-radius:10px;}
.top-bar{padding:20px 30px;display:flex;justify-content:space-between;align-items:center;}
.logo{height:60px;object-fit:contain;}
.theme-toggle{background:var(--orange);border:none;padding:9px 18px;border-radius:30px;cursor:pointer;font-size:11px;font-weight:700;color:#fff;text-transform:uppercase;display:flex;align-items:center;gap:6px;transition:transform .3s,filter .3s;box-shadow:0 4px 8px rgba(0,0,0,.15);white-space:nowrap;}
.theme-toggle:hover{transform:scale(1.05);filter:brightness(1.1);}
.card{width:calc(100% - 80px);max-width:1200px;margin:0 auto;background:var(--lilac);border-radius:12px;overflow:hidden;box-shadow:0 4px 12px rgba(0,0,0,.1);}
.card-header{background:var(--white);padding:6px 30px;display:flex;justify-content:center;align-items:center;gap:20px;border-bottom:2px solid rgba(0,0,0,.1);}
.card-header img{width:48px;height:48px;object-fit:cover;border-radius:8px;}
.card-header h2{font-family:'Oswald',sans-serif;font-size:28px;font-weight:700;color:var(--black);text-transform:uppercase;}
[data-theme="dark"] .card-header h2{color:#fff;}
.card-body{padding:30px 40px 40px;}
.intro{text-align:center;margin-bottom:20px;color:rgba(0,0,0,.8);font-weight:600;letter-spacing:.6px;text-transform:uppercase;font-size:14px;}
[data-theme="dark"] .intro{color:rgba(232,230,227,.9);}
form{display:grid;grid-template-columns:repeat(auto-fit,minmax(280px,1fr));gap:14px 20px;}
.form-field{display:flex;flex-direction:column;gap:6px;}
.full-width{grid-column:1/-1;}
label{font-weight:700;color:var(--black);font-size:13px;text-transform:uppercase;}
.input-group{position:relative;display:flex;align-items:center;}
.input-group .fa-icon{position:absolute;left:12px;font-size:15px;color:var(--black);opacity:.9;}
input,select{width:100%;padding:11px 40px;border-radius:8px;border:2px solid transparent;font-size:14px;background:var(--white);color:var(--black);outline:none;transition:border .3s;font-family:'Montserrat',sans-serif;}
input:focus,select:focus{border-color:var(--orange);}
input::placeholder{color:#999;}
select{appearance:none;cursor:pointer;}
.toggle-pass{position:absolute;right:10px;top:50%;transform:translateY(-50%);background:transparent;border:none;font-size:18px;cursor:pointer;}
.error-msg{color:var(--error);font-size:12px;font-weight:600;}
.btn{padding:12px;border-radius:30px;border:none;background:var(--orange);color:#fff;font-weight:800;font-size:15px;text-transform:uppercase;cursor:pointer;transition:all .3s;font-family:'Montserrat',sans-serif;}
.btn:hover{transform:scale(1.05);background:#ffab5c;}
.links{text-align:center;}
.links a{color:#fff;text-decoration:none;font-weight:700;font-size:13px;}
.links a:hover{color:var(--orange);}
.flash-error{padding:10px 16px;background:rgba(231,76,60,.12);color:#e74c3c;border-radius:8px;font-size:13px;font-weight:700;margin-bottom:10px;}
@media(max-width:768px){form{grid-template-columns:1fr;}.card{width:calc(100% - 40px);}}.card-body{max-width:1400px;margin:0 auto;}
</style>
</head>
<body>
<div class="top-bar">
  <img id="logoImg" src="https://res.cloudinary.com/djuxw5hyd/image/upload/v1761144577/logo_grain_store_n6q9zt.png" alt="Grain Store" class="logo">
  <button class="theme-toggle" id="themeToggle"><span id="themeIcon">🌙</span><span id="themeText">Modo Oscuro</span></button>
</div>

<div class="card">
  <div class="card-header">
    <img src="https://tse3.mm.bing.net/th/id/OIP.eMZZVB-P0pa0Xco82IJQGgHaHa?rs=1&pid=ImgDetMain" alt="registro">
    <h2>REGISTRO DE USUARIO</h2>
  </div>
  <div class="card-body">
    <div class="intro">Complete el formulario con sus datos personales</div>

    <c:if test="${not empty error}">
      <div class="flash-error full-width"><i class="fa-solid fa-circle-xmark"></i> <c:out value="${error}"/></div>
    </c:if>

    <form action="${pageContext.request.contextPath}/registro" method="POST" novalidate>
      <div class="form-field">
        <label>Nombre *</label>
        <div class="input-group"><i class="fa-solid fa-user fa-icon"></i>
          <input type="text" name="nombre" placeholder="Ingrese su nombre" required value="<c:out value='${param.nombre}'/>">
        </div>
      </div>
      <div class="form-field">
        <label>Apellido *</label>
        <div class="input-group"><i class="fa-solid fa-user fa-icon"></i>
          <input type="text" name="apellido" placeholder="Ingrese su apellido" required value="<c:out value='${param.apellido}'/>">
        </div>
      </div>
      <div class="form-field">
        <label>Cédula *</label>
        <div class="input-group"><i class="fa-solid fa-id-card fa-icon"></i>
          <input type="text" name="cedula" placeholder="Número de cédula" required value="<c:out value='${param.cedula}'/>">
        </div>
      </div>
      <div class="form-field">
        <label>Fecha de nacimiento *</label>
        <div class="input-group"><i class="fa-solid fa-calendar fa-icon"></i>
          <input type="date" name="fecha" required value="<c:out value='${param.fecha}'/>">
        </div>
      </div>
      <div class="form-field">
        <label>Género *</label>
        <div class="input-group"><i class="fa-solid fa-venus-mars fa-icon"></i>
          <select name="genero" required>
            <option value="" disabled selected>Seleccione género</option>
            <option value="Masculino">Masculino</option>
            <option value="Femenino">Femenino</option>
            <option value="Otro">Otro</option>
          </select>
        </div>
      </div>
      <div class="form-field">
        <label>Teléfono *</label>
        <div class="input-group"><i class="fa-solid fa-phone fa-icon"></i>
          <input type="text" name="telefono" placeholder="Teléfono de contacto" required value="<c:out value='${param.telefono}'/>">
        </div>
      </div>
      <div class="form-field">
        <label>Rol *</label>
        <div class="input-group"><i class="fa-solid fa-user-tag fa-icon"></i>
          <select name="rol" required style="appearance:none;cursor:pointer;padding-right:40px;">
            <option value="" disabled selected>Seleccione su rol</option>
            <option value="ADMINISTRADOR">Administrador</option>
            <option value="VENDEDOR">Vendedor</option>
            <option value="CONTADOR">Contador</option>
          </select>
          <span style="position:absolute;right:12px;pointer-events:none;font-size:13px;color:var(--black);opacity:.8;">&#9660;</span>
        </div>
      </div>
      <div class="form-field">
        <label>Correo electrónico *</label>
        <div class="input-group"><i class="fa-solid fa-envelope fa-icon"></i>
          <input type="email" name="correo" placeholder="correo@ejemplo.com" required value="<c:out value='${param.correo}'/>">
        </div>
      </div>
      <div class="form-field">
        <label>Dirección *</label>
        <div class="input-group"><i class="fa-solid fa-location-dot fa-icon"></i>
          <input type="text" name="direccion" placeholder="Dirección de residencia" required value="<c:out value='${param.direccion}'/>">
        </div>
      </div>
      <div class="form-field">
        <label>Contraseña *</label>
        <div class="input-group"><i class="fa-solid fa-lock fa-icon"></i>
          <input type="password" id="pwd" name="password" placeholder="Mínimo 8 caracteres" required>
          <button type="button" class="toggle-pass" onclick="togglePwd('pwd',this)">🙈</button>
        </div>
        <small style="color:#aaa;font-size:11px;">Debe incluir mayúsculas, minúsculas, números y símbolos.</small>
      </div>
      <div class="form-field">
        <label>Confirmar contraseña *</label>
        <div class="input-group"><i class="fa-solid fa-lock fa-icon"></i>
          <input type="password" id="pwd2" name="confPassword" placeholder="Repita su contraseña" required>
          <button type="button" class="toggle-pass" onclick="togglePwd('pwd2',this)">🙈</button>
        </div>
        <div class="error-msg" id="confPwdErr"></div>
      </div>
      <div class="form-field full-width">
        <button class="btn" type="submit">REGISTRAR USUARIO</button>
      </div>
      <div class="form-field full-width links">
        <a href="${pageContext.request.contextPath}/login">← Volver a iniciar sesión</a>
      </div>
    </form>
  </div>
</div>

<script>
const LOGO_L='https://res.cloudinary.com/djuxw5hyd/image/upload/v1761144577/logo_grain_store_n6q9zt.png';
const LOGO_D='https://res.cloudinary.com/djuxw5hyd/image/upload/v1761144577/logo_grain__store01_zyytpm.png';
function applyTheme(t){
  const l=document.getElementById('logoImg');
  if(t==='dark'){document.body.setAttribute('data-theme','dark');document.getElementById('themeIcon').textContent='☀️';document.getElementById('themeText').textContent='Modo Claro';l.src=LOGO_D;}
  else{document.body.removeAttribute('data-theme');document.getElementById('themeIcon').textContent='🌙';document.getElementById('themeText').textContent='Modo Oscuro';l.src=LOGO_L;}
}
applyTheme(localStorage.getItem('theme')||'light');
document.getElementById('themeToggle').addEventListener('click',()=>{
  const n=document.body.getAttribute('data-theme')==='dark'?'light':'dark';applyTheme(n);localStorage.setItem('theme',n);
});
function togglePwd(id,btn){const i=document.getElementById(id);const h=i.type==='password';i.type=h?'text':'password';btn.textContent=h?'👁️':'🙈';}
document.querySelector('form').addEventListener('submit',function(e){
  const p=document.getElementById('pwd').value;
  const p2=document.getElementById('pwd2').value;
  const err=document.getElementById('confPwdErr');
  if(p!==p2){err.textContent='Las contraseñas no coinciden.';e.preventDefault();}
  else err.textContent='';
});
</script>
</body>
</html>
