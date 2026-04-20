<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Grain Store - Iniciar Sesion</title>
<link rel="icon" type="image/png" href="https://res.cloudinary.com/djuxw5hyd/image/upload/v1761330166/favicon_principal_y6kfhp.jpg"/>
<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;600;700;800;900&family=Oswald:wght@500;700&display=swap" rel="stylesheet">
<style>
:root{--mint:#cfeedd;--lilac:#b19cd9;--orange:#e59442;--black:#0b0b0b;--white:#fff;--error:#d32f2f;}
[data-theme="dark"]{--mint:#0f1419;--lilac:#1a1625;--orange:#ff9f43;--black:#e8e6e3;--white:#1e1e1e;--error:#ff6b6b;}
*{box-sizing:border-box;margin:0;padding:0;}
html,body{min-height:100%;font-family:'Montserrat',sans-serif;background:var(--mint);transition:background .3s;}
body{display:flex;flex-direction:column;align-items:center;justify-content:center;padding:24px;gap:20px;margin-left:50%;}
.bg-image{position:fixed;top:0;left:0;width:50%;height:100vh;
  background-image:url('https://res.cloudinary.com/djuxw5hyd/image/upload/v1761244227/pantalla_pop9e9.png');
  background-size:cover;background-position:center;z-index:0;pointer-events:none;}
.main-logo{width:100%;max-width:440px;display:flex;justify-content:center;}
.main-logo img{width:200px;height:auto;}
.card{width:440px;max-width:100%;background:var(--lilac);border-radius:12px;box-shadow:0 10px 20px rgba(0,0,0,.12);overflow:hidden;z-index:2;}
.card-header{background:var(--white);padding:8px 20px;display:flex;align-items:center;justify-content:center;gap:25px;border-bottom:2px solid rgba(0,0,0,.1);}
.card-header img{width:48px;height:48px;object-fit:cover;border-radius:8px;}
.card-header .title{font-family:'Oswald',sans-serif;font-size:28px;font-weight:700;color:var(--black);text-transform:uppercase;}
[data-theme="dark"] .card-header .title{color:#fff;}
.card-body{padding:14px 30px 22px;}
.intro{text-align:center;margin-bottom:24px;color:rgba(0,0,0,.8);font-weight:500;letter-spacing:.6px;text-transform:uppercase;font-size:14px;}
[data-theme="dark"] .intro{color:rgba(232,230,227,.9);}
form{display:flex;flex-direction:column;gap:12px;}
label{font-weight:800;color:var(--black);font-size:13px;text-transform:uppercase;letter-spacing:.8px;transition:color .3s;}
[data-theme="dark"] label{color:var(--black);}

/* INPUT GROUP — el truco: padding-right grande para que el ojo no encima */
.input-group{position:relative;display:flex;align-items:center;width:100%;}
.input-group .fa-icon{position:absolute;left:12px;font-size:15px;color:var(--black);opacity:.8;z-index:1;pointer-events:none;}
.input-group input,
.input-group select{
  width:100%;
  padding:12px 44px 12px 40px; /* left=icono, right=espacio para el ojo */
  border-radius:8px;
  border:2px solid transparent;
  font-size:15px;
  background:var(--white);
  color:var(--black);
  outline:none;
  transition:border .3s;
  font-family:'Montserrat',sans-serif;
}
.input-group input:focus,
.input-group select:focus{border-color:var(--orange);}
.input-group input::placeholder{color:#999;}
.input-group select{appearance:none;cursor:pointer;font-weight:600;}

/* OJO — tamaño fijo, no afecta el input */
.eye-btn{
  position:absolute;
  right:10px;
  top:50%;
  transform:translateY(-50%);
  width:28px;
  height:28px;
  background:transparent;
  border:none;
  cursor:pointer;
  font-size:17px;
  display:flex;
  align-items:center;
  justify-content:center;
  z-index:2;
  padding:0;
  line-height:1;
}

.select-arrow{position:absolute;right:12px;pointer-events:none;font-size:13px;color:var(--black);opacity:.8;z-index:2;}

.error-msg{color:var(--error);font-size:12px;font-weight:600;margin-top:2px;}
.flash-ok{margin:8px 0;padding:10px 14px;background:rgba(39,174,96,.15);color:#27ae60;border-radius:8px;font-size:13px;font-weight:700;}
.flash-err{margin:8px 0;padding:10px 14px;background:rgba(231,76,60,.12);color:#e74c3c;border-radius:8px;font-size:13px;font-weight:700;}
.btn{padding:13px;border-radius:30px;border:none;background:var(--orange);color:#fff;font-weight:800;font-size:16px;text-transform:uppercase;cursor:pointer;transition:all .3s;font-family:'Montserrat',sans-serif;width:100%;}
.btn:hover{transform:scale(1.05);background:#ffab5c;box-shadow:0 6px 18px rgba(0,0,0,.2);}
.links{margin-top:14px;display:flex;justify-content:center;gap:18px;font-weight:700;font-size:13px;}
.links a{color:#fff;text-decoration:none;}
.links a:hover{color:var(--orange);}
.theme-toggle-container{position:fixed;top:24px;right:24px;z-index:1000;}
.theme-toggle{background:var(--orange);border:none;padding:9px 18px;border-radius:30px;cursor:pointer;font-size:11px;font-weight:700;color:#fff;text-transform:uppercase;display:flex;align-items:center;gap:6px;transition:transform .3s,filter .3s;box-shadow:0 4px 8px rgba(0,0,0,.15);white-space:nowrap;}
.theme-toggle:hover{transform:scale(1.05);filter:brightness(1.1);}
@media(max-width:1200px){.bg-image{display:none;}body{margin-left:0;}}
@media(max-width:600px){.card{width:100%;}.card-body{padding:14px 18px 18px;}}
</style>
</head>
<body>
<div class="bg-image"></div>

<div class="theme-toggle-container">
  <button class="theme-toggle" id="themeToggle">
    <span id="themeIcon">🌙</span>
    <span id="themeText">Modo Oscuro</span>
  </button>
</div>

<div class="main-logo">
  <img id="mainLogo"
       src="https://res.cloudinary.com/djuxw5hyd/image/upload/v1761144577/logo_grain_store_n6q9zt.png"
       alt="Grain Store">
</div>

<div class="card">
  <div class="card-header">
    <img src="https://tse1.mm.bing.net/th/id/OIP.xBzzZTHCwcUAttREE483WAHaHa?rs=1&pid=ImgDetMain" alt="login">
    <div class="title">INICIAR SESION</div>
  </div>
  <div class="card-body">
    <div class="intro">INGRESE SUS DATOS PARA ACCEDER</div>

    <c:if test="${not empty flash}">
      <div class="flash-ok"><i class="fa-solid fa-circle-check"></i> <c:out value="${flash}"/></div>
    </c:if>
    <c:if test="${not empty error}">
      <div class="flash-err"><i class="fa-solid fa-circle-xmark"></i> <c:out value="${error}"/></div>
    </c:if>

    <form action="${pageContext.request.contextPath}/login" method="POST" novalidate>

      <label for="user">Correo electronico</label>
      <div class="input-group">
        <i class="fa-solid fa-envelope fa-icon"></i>
        <input type="email" id="user" name="user"
               placeholder="INGRESE SU CORREO"
               value="<c:out value='${correo}'/>" required>
      </div>
      <div class="error-msg" id="emailErr"></div>

      <label for="password">Contrasena</label>
      <div class="input-group">
        <i class="fa-solid fa-lock fa-icon"></i>
        <input type="password" id="password" name="password"
               placeholder="INGRESE SU CONTRASENA" required>
        <button type="button" class="eye-btn" id="togglePwd">🙈</button>
      </div>
      <div class="error-msg" id="pwdErr"></div>

      <label for="role">Rol</label>
      <div class="input-group">
        <i class="fa-solid fa-user-tag fa-icon"></i>
        <select id="role" name="role" required>
          <option value="" disabled ${empty rolSel ? 'selected' : ''}>SELECCIONE SU ROL</option>
          <option value="ADMINISTRADOR" ${rolSel == 'ADMINISTRADOR' ? 'selected' : ''}>ADMINISTRADOR</option>
          <option value="VENDEDOR"      ${rolSel == 'VENDEDOR'      ? 'selected' : ''}>VENDEDOR</option>
          <option value="CONTADOR"      ${rolSel == 'CONTADOR'      ? 'selected' : ''}>CONTADOR</option>
        </select>
        <span class="select-arrow">&#9660;</span>
      </div>
      <div class="error-msg" id="roleErr"></div>

      <button class="btn" type="submit">INGRESAR</button>

      <div class="links">
        <a href="${pageContext.request.contextPath}/registro">CREAR USUARIO</a>
      </div>
    </form>
  </div>
</div>

<script>
var LOGO_L = 'https://res.cloudinary.com/djuxw5hyd/image/upload/v1761144577/logo_grain_store_n6q9zt.png';
var LOGO_D = 'https://res.cloudinary.com/djuxw5hyd/image/upload/v1761144577/logo_grain__store01_zyytpm.png';

function applyTheme(t) {
  var logo = document.getElementById('mainLogo');
  if (t === 'dark') {
    document.body.setAttribute('data-theme','dark');
    document.getElementById('themeIcon').textContent = '☀️';
    document.getElementById('themeText').textContent = 'Modo Claro';
    logo.src = LOGO_D;
  } else {
    document.body.removeAttribute('data-theme');
    document.getElementById('themeIcon').textContent = '🌙';
    document.getElementById('themeText').textContent = 'Modo Oscuro';
    logo.src = LOGO_L;
  }
}
applyTheme(localStorage.getItem('theme') || 'light');

document.getElementById('themeToggle').addEventListener('click', function() {
  var cur = document.body.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
  applyTheme(cur);
  localStorage.setItem('theme', cur);
});

// Ojo de contraseña — NO encoge el input
document.getElementById('togglePwd').addEventListener('click', function() {
  var inp = document.getElementById('password');
  var isHidden = inp.type === 'password';
  inp.type = isHidden ? 'text' : 'password';
  this.textContent = isHidden ? '👁️' : '🙈';
});

// Validación básica antes de enviar
document.querySelector('form').addEventListener('submit', function(e) {
  var ok = true;
  document.getElementById('emailErr').textContent = '';
  document.getElementById('pwdErr').textContent   = '';
  document.getElementById('roleErr').textContent  = '';

  var email = document.getElementById('user').value.trim();
  var pass  = document.getElementById('password').value.trim();
  var role  = document.getElementById('role').value;

  if (!email) {
    document.getElementById('emailErr').textContent = 'Ingresa tu correo.';
    ok = false;
  }
  if (!pass) {
    document.getElementById('pwdErr').textContent = 'Ingresa tu contrasena.';
    ok = false;
  }
  if (!role) {
    document.getElementById('roleErr').textContent = 'Selecciona un rol.';
    ok = false;
  }
  if (!ok) e.preventDefault();
});
</script>
</body>
</html>
