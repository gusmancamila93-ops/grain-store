<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%
    com.grainstore.model.Usuario __u = (com.grainstore.model.Usuario)
        session.getAttribute("authUser");
    String __rol = (__u != null && __u.getRol() != null) ? __u.getRol().getCodigo() : "";
    request.setAttribute("__rol", __rol);
    request.setAttribute("__usuario", __u);
%>
<!DOCTYPE html>
<html lang="es">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Grain Store - ${param.titulo}</title>
<link rel="icon" type="image/png"
      href="https://res.cloudinary.com/djuxw5hyd/image/upload/v1773189424/ChatGPT_Image_10_mar_2026_19_34_56_k5rkdw.png"/>
<link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" rel="stylesheet">
<link href="https://fonts.googleapis.com/css2?family=Montserrat:wght@400;600;700;800;900&family=Oswald:wght@500;700&display=swap" rel="stylesheet">
<script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
<style>
:root{--mint:#cfeedd;--lilac:#b19cd9;--orange:#e59442;--black:#0b0b0b;--white:#ffffff;--sidebar-text:#ffffff;--card-shadow:0 8px 24px rgba(0,0,0,.10);--tr:.3s ease;}
[data-theme="dark"]{--mint:#0f1419;--lilac:#1a1625;--orange:#ff9f43;--black:#e8e6e3;--white:#1e1e1e;--sidebar-text:#e8e6e3;--card-shadow:0 8px 24px rgba(0,0,0,.35);}
*{box-sizing:border-box;margin:0;padding:0;}
::-webkit-scrollbar{width:8px;height:8px;}::-webkit-scrollbar-track{background:var(--mint);}::-webkit-scrollbar-thumb{background:var(--orange);border-radius:10px;border:2px solid var(--mint);}::-webkit-scrollbar-thumb:hover{background:#ffab5c;}*{scrollbar-width:thin;scrollbar-color:var(--orange) var(--mint);}
html,body{height:100%;font-family:'Montserrat',sans-serif;background:var(--mint);transition:background var(--tr);}
body{display:flex;min-height:100vh;}
.overlay{display:none;position:fixed;inset:0;background:rgba(0,0,0,.45);z-index:99;}.overlay.active{display:block;}
.sidebar{width:250px;min-width:250px;background:var(--lilac);display:flex;flex-direction:column;position:sticky;top:0;height:100vh;overflow-y:auto;z-index:100;transition:background var(--tr),transform var(--tr);box-shadow:4px 0 20px rgba(0,0,0,.12);}
.sidebar-logo{padding:24px 20px 18px;display:flex;flex-direction:column;align-items:center;border-bottom:1px solid rgba(255,255,255,.15);background:#cfeedd;transition:background .3s;}
[data-theme="dark"] .sidebar-logo{background:rgba(0,0,0,.2);}
.sidebar-logo img{height:56px;object-fit:contain;filter:drop-shadow(0 2px 8px rgba(0,0,0,.2));}
.sidebar-panel-label{color:#1a6e3c;font-size:10px;font-weight:800;text-transform:uppercase;letter-spacing:2px;margin-top:8px;transition:color .3s;}
[data-theme="dark"] .sidebar-panel-label{color:rgba(255,255,255,.6);}
.sidebar-nav{flex:1;padding:16px 12px;display:flex;flex-direction:column;gap:4px;}
.nav-label{color:rgba(255,255,255,.6);font-size:9px;font-weight:800;text-transform:uppercase;letter-spacing:2px;padding:10px 12px 4px;}
.sidebar-nav a{color:var(--sidebar-text);text-decoration:none;font-weight:700;font-size:13px;padding:11px 14px;border-radius:10px;display:flex;gap:12px;align-items:center;transition:background var(--tr),transform .2s;}
.sidebar-nav a i{width:18px;text-align:center;font-size:15px;flex-shrink:0;}
.sidebar-nav a:hover{background:rgba(255,255,255,.13);transform:translateX(3px);}
.sidebar-nav a.active{background:var(--orange);color:#fff;box-shadow:0 4px 14px rgba(229,148,66,.4);}
.sidebar-bottom{padding:16px 12px;border-top:1px solid rgba(255,255,255,.15);}
.sidebar-bottom a{color:#ff6b6b;text-decoration:none;font-weight:700;font-size:13px;padding:11px 14px;border-radius:10px;display:flex;gap:12px;align-items:center;transition:background var(--tr),transform .2s;}
.sidebar-bottom a:hover{background:rgba(255,107,107,.15);transform:translateX(3px);}
.sidebar-bottom a i{width:18px;text-align:center;font-size:15px;}
.main{flex:1;min-width:0;display:flex;flex-direction:column;overflow-x:auto;}
.topbar{background:var(--white);padding:14px 28px;display:flex;justify-content:space-between;align-items:center;gap:14px;flex-wrap:wrap;border-bottom:2px solid rgba(177,156,217,.2);box-shadow:0 2px 10px rgba(0,0,0,.06);position:sticky;top:0;z-index:50;transition:background var(--tr);}
.topbar-left{display:flex;align-items:center;gap:12px;}
.hamburger{display:none;background:none;border:none;font-size:22px;color:var(--black);cursor:pointer;padding:4px;}
.topbar-right{display:flex;align-items:center;gap:14px;}
.theme-toggle{background:var(--orange);border:none;padding:9px 18px;border-radius:30px;cursor:pointer;font-size:11px;font-weight:700;color:#fff;text-transform:uppercase;display:flex;align-items:center;gap:6px;transition:transform .3s,filter .3s;box-shadow:0 4px 8px rgba(0,0,0,.15);white-space:nowrap;}
.theme-toggle:hover{transform:scale(1.05);filter:brightness(1.1);}
.profile{display:flex;align-items:center;gap:10px;cursor:pointer;}
.avatar{width:42px;height:42px;border-radius:50%;background:var(--orange);display:flex;justify-content:center;align-items:center;color:#fff;font-weight:900;font-size:16px;overflow:hidden;border:3px solid var(--lilac);box-shadow:0 3px 10px rgba(0,0,0,.15);flex-shrink:0;}
.profile-name{font-weight:700;font-size:13px;color:var(--black);transition:color var(--tr);}
.profile-role{font-size:10px;color:var(--orange);font-weight:700;text-transform:uppercase;}
.content{padding:28px;flex:1;min-width:320px;}
/* Cards */
.cards{display:grid;grid-template-columns:repeat(auto-fit,minmax(210px,1fr));gap:20px;margin-bottom:28px;}
.card{background:var(--white);padding:22px 24px;padding-top:36px;border-radius:16px;box-shadow:var(--card-shadow);display:flex;align-items:center;gap:18px;transition:transform .25s,box-shadow .25s,background var(--tr);cursor:default;position:relative;overflow:visible;min-width:0;}
.card::before{content:'';position:absolute;bottom:0;left:0;height:4px;width:100%;background:var(--orange);transform:scaleX(0);transform-origin:left;transition:transform .3s;border-radius:0 0 16px 16px;}
.card:hover::before{transform:scaleX(1);}
.card:hover{transform:translateY(-5px);box-shadow:0 16px 40px rgba(0,0,0,.14);}
.card-icon{width:54px;height:54px;border-radius:14px;display:flex;align-items:center;justify-content:center;font-size:22px;flex-shrink:0;}
.card-icon.green{background:rgba(207,238,221,.7);color:#27ae60;}
.card-icon.red{background:rgba(255,107,107,.15);color:#e74c3c;}
.card-icon.purple{background:rgba(177,156,217,.3);color:#8b5cf6;}
.card-icon.blue{background:rgba(52,152,219,.15);color:#3498db;}
.card-icon.orange{background:rgba(229,148,66,.15);color:var(--orange);}
[data-theme="dark"] .card-icon.green{background:rgba(39,174,96,.18);}
[data-theme="dark"] .card-icon.red{background:rgba(231,76,60,.18);}
[data-theme="dark"] .card-icon.purple{background:rgba(139,92,246,.18);}
.card-info h3{font-size:12px;font-weight:700;color:#888;text-transform:uppercase;letter-spacing:.8px;margin-bottom:4px;}
.card-info p{font-size:26px;font-weight:900;color:var(--orange);font-family:'Oswald',sans-serif;transition:color var(--tr);}
.card-badge{position:absolute;top:14px;right:14px;background:rgba(229,148,66,.12);color:var(--orange);font-size:10px;font-weight:800;padding:3px 8px;border-radius:20px;text-transform:uppercase;}
/* Tabla */
.panel{background:var(--white);border-radius:16px;box-shadow:var(--card-shadow);transition:background var(--tr);margin-bottom:24px;}
.panel-header{display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:10px;padding:20px 24px 0;}
.panel-header h3{font-size:14px;font-weight:800;color:var(--black);text-transform:uppercase;letter-spacing:.5px;transition:color var(--tr);}
.panel-header h3 i{color:var(--orange);margin-right:8px;}
.section-badge{background:var(--mint);color:var(--lilac);font-size:10px;font-weight:800;padding:4px 10px;border-radius:20px;text-transform:uppercase;}
.table-wrap{overflow-x:auto;padding:0 24px 24px;}
table{width:100%;border-collapse:collapse;min-width:500px;}
thead tr{background:var(--lilac);}
[data-theme="dark"] thead tr{background:rgba(177,156,217,.25);}
th{font-size:11px;font-weight:800;color:#fff;text-transform:uppercase;letter-spacing:.8px;padding:11px 14px;text-align:left;white-space:nowrap;}
td{padding:12px 14px;font-size:13px;color:var(--black);border-top:1px solid rgba(0,0,0,.05);transition:color var(--tr),background var(--tr);white-space:nowrap;}
[data-theme="dark"] td{border-top-color:rgba(255,255,255,.07);}
tbody tr:hover td{background:rgba(229,148,66,.05);}
.monto-cell{font-weight:800;color:var(--orange)!important;}
/* Badges */
.badge{display:inline-flex;align-items:center;gap:4px;padding:3px 10px;border-radius:20px;font-size:10px;font-weight:800;text-transform:uppercase;}
.badge-pagado{background:rgba(39,174,96,.12);color:#27ae60;}
.badge-pendiente{background:rgba(229,148,66,.12);color:var(--orange);}
.badge-anulado{background:rgba(231,76,60,.12);color:#e74c3c;}
.badge-normal{background:rgba(39,174,96,.12);color:#27ae60;}
.badge-bajo{background:rgba(241,196,15,.15);color:#d4a017;}
.badge-agotado{background:rgba(231,76,60,.12);color:#e74c3c;}
.badge-frecuente{background:rgba(229,148,66,.14);color:var(--orange);}
.badge-ocasional{background:rgba(139,92,246,.14);color:#8b5cf6;}
.badge-nuevo{background:rgba(39,174,96,.14);color:#27ae60;}
.badge-contado{background:rgba(39,174,96,.12);color:#27ae60;}
.badge-credito{background:rgba(229,148,66,.12);color:var(--orange);}
/* Botones */
.btn{display:inline-flex;align-items:center;gap:8px;font-family:'Montserrat',sans-serif;font-weight:700;font-size:12px;text-transform:uppercase;padding:10px 20px;border-radius:30px;border:none;cursor:pointer;text-decoration:none;transition:transform .2s,box-shadow .2s,background .2s;white-space:nowrap;}
.btn:hover{transform:scale(1.04);}
.btn-primary{background:var(--orange);color:#fff;box-shadow:0 4px 14px rgba(229,148,66,.35);}
.btn-primary:hover{background:#ffab5c;}
.btn-secondary{background:var(--white);color:var(--black);border:2px solid rgba(177,156,217,.4);box-shadow:0 2px 8px rgba(0,0,0,.08);}
.btn-secondary:hover{border-color:var(--lilac);}
.btn-danger{background:rgba(231,76,60,.1);color:#e74c3c;border:2px solid rgba(231,76,60,.25);}
.btn-danger:hover{background:rgba(231,76,60,.2);}
.btn-icon{width:34px;height:34px;border-radius:10px;border:none;display:flex;align-items:center;justify-content:center;font-size:14px;cursor:pointer;transition:transform .2s,background .2s;}
.btn-icon:hover{transform:scale(1.12);}
.btn-edit{background:rgba(177,156,217,.2);color:#8b5cf6;}.btn-edit:hover{background:rgba(177,156,217,.4);}
.btn-delete{background:rgba(231,76,60,.12);color:#e74c3c;}.btn-delete:hover{background:rgba(231,76,60,.25);}
/* Flash */
.flash-msg{padding:14px 20px;border-radius:12px;font-size:13px;font-weight:700;margin-bottom:20px;display:flex;align-items:center;gap:10px;animation:fadeUp .4s ease;}
.flash-success{background:rgba(39,174,96,.12);color:#27ae60;border:1px solid rgba(39,174,96,.3);}
.flash-error{background:rgba(231,76,60,.10);color:#e74c3c;border:1px solid rgba(231,76,60,.3);}
/* Form */
.card-box{background:var(--white);border-radius:18px;box-shadow:var(--card-shadow);padding:26px;transition:background var(--tr);}
.card-box-header{display:flex;align-items:center;gap:10px;margin-bottom:20px;}
.card-box-header h2{font-size:14px;font-weight:800;text-transform:uppercase;color:var(--black);}
.card-box-header .box-icon{width:36px;height:36px;border-radius:10px;background:rgba(229,148,66,.15);color:var(--orange);display:flex;align-items:center;justify-content:center;font-size:16px;}
.form-group{margin-bottom:14px;}
.form-group label{display:block;font-size:11px;font-weight:800;text-transform:uppercase;color:#888;letter-spacing:.8px;margin-bottom:5px;}
.form-control{width:100%;padding:10px 13px;border-radius:11px;border:2px solid rgba(177,156,217,.35);background:var(--mint);color:var(--black);font-family:'Montserrat',sans-serif;font-size:13px;font-weight:600;outline:none;transition:border-color .2s,background var(--tr);}
.form-control:focus{border-color:var(--orange);box-shadow:0 0 0 3px rgba(229,148,66,.18);}
.form-row{display:grid;grid-template-columns:1fr 1fr;gap:11px;}
.page-header{display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:14px;margin-bottom:24px;}
.page-header-left h1{font-family:'Oswald',sans-serif;font-size:26px;font-weight:700;text-transform:uppercase;color:var(--black);letter-spacing:1px;transition:color var(--tr);}
.page-header-left p{font-size:13px;color:#888;font-weight:600;margin-top:2px;}
/* Modal */
.modal-overlay{display:none;position:fixed;inset:0;background:rgba(0,0,0,.55);z-index:300;align-items:center;justify-content:center;padding:16px;}
.modal-overlay.active{display:flex;}
.modal{background:var(--white);border-radius:20px;padding:28px;width:100%;max-width:520px;max-height:92vh;overflow-y:auto;box-shadow:0 20px 60px rgba(0,0,0,.25);animation:modalIn .3s ease;transition:background var(--tr);}
@keyframes modalIn{from{opacity:0;transform:scale(.93) translateY(20px);}to{opacity:1;transform:scale(1) translateY(0);}}
.modal-header{display:flex;align-items:center;justify-content:space-between;margin-bottom:22px;}
.modal-header h3{font-size:15px;font-weight:800;color:var(--black);text-transform:uppercase;}
.modal-close{background:none;border:none;font-size:20px;color:#aaa;cursor:pointer;}
.modal-close:hover{color:#e74c3c;}
.modal-footer{display:flex;gap:10px;margin-top:18px;}
/* Toast */
.toast{position:fixed;bottom:28px;right:28px;padding:14px 22px;border-radius:14px;font-size:13px;font-weight:700;box-shadow:0 8px 28px rgba(0,0,0,.2);z-index:999;display:flex;align-items:center;gap:10px;transform:translateY(80px);opacity:0;transition:all .4s ease;}
.toast.show{transform:translateY(0);opacity:1;}
.toast-success{background:#27ae60;color:#fff;}
.toast-error{background:#e74c3c;color:#fff;}
.toast-warning{background:#f39c12;color:#fff;}
.empty-state{text-align:center;padding:40px 10px;color:#aaa;font-size:13px;font-weight:600;}
.empty-state i{font-size:36px;margin-bottom:10px;display:block;opacity:.4;}
@keyframes fadeUp{from{opacity:0;transform:translateY(16px);}to{opacity:1;transform:translateY(0);}}
@media(max-width:780px){.sidebar{position:fixed;left:0;top:0;height:100%;transform:translateX(-100%);}.sidebar.open{transform:translateX(0);}.hamburger{display:block;}.content{padding:18px;}.topbar{padding:12px 16px;}.theme-toggle .theme-text{display:none;}.profile-name,.profile-role{display:none;}}
@media(max-width:480px){.cards{grid-template-columns:1fr;}.form-row{grid-template-columns:1fr;}}
</style>
</head>
<body>
<div class="overlay" id="overlay" onclick="closeSidebar()"></div>

<div class="sidebar" id="sidebar">
  <div class="sidebar-logo">
    <img src="https://res.cloudinary.com/djuxw5hyd/image/upload/v1761144577/logo_grain_store_n6q9zt.png"
         alt="Grain Store" id="sidebarLogo">
    <span class="sidebar-panel-label">
      <c:choose>
        <c:when test="${__rol == 'ADMINISTRADOR'}">Panel Administrador</c:when>
        <c:when test="${__rol == 'VENDEDOR'}">Panel Vendedor</c:when>
        <c:otherwise>Panel Contador</c:otherwise>
      </c:choose>
    </span>
  </div>

  <nav class="sidebar-nav">
    <div class="nav-label">Principal</div>
    <a href="${pageContext.request.contextPath}/dashboard"
       class="${param.activePage == 'dashboard' ? 'active' : ''}">
      <i class="fa-solid fa-gauge-high"></i> Dashboard
    </a>

    <c:if test="${__rol != 'CONTADOR'}">
      <a href="${pageContext.request.contextPath}/ventas"
         class="${param.activePage == 'ventas' ? 'active' : ''}">
        <i class="fa-solid fa-chart-line"></i> Ventas
      </a>
    </c:if>
    <c:if test="${__rol == 'CONTADOR'}">
      <a href="${pageContext.request.contextPath}/ventas"
         class="${param.activePage == 'ventas' ? 'active' : ''}">
        <i class="fa-solid fa-chart-line"></i> Ver Ventas
      </a>
    </c:if>

    <div class="nav-label" style="margin-top:8px;">Gestión</div>
    <a href="${pageContext.request.contextPath}/clientes"
       class="${param.activePage == 'clientes' ? 'active' : ''}">
      <i class="fa-solid fa-users"></i> Clientes
    </a>
    <a href="${pageContext.request.contextPath}/productos"
       class="${param.activePage == 'productos' ? 'active' : ''}">
      <i class="fa-solid fa-boxes-stacked"></i> Productos
    </a>
    <a href="${pageContext.request.contextPath}/reportes"
       class="${param.activePage == 'reportes' ? 'active' : ''}">
      <i class="fa-solid fa-chart-bar"></i> Reportes
    </a>

    <c:if test="${__rol == 'ADMINISTRADOR'}">
      <a href="${pageContext.request.contextPath}/usuarios"
         class="${param.activePage == 'usuarios' ? 'active' : ''}">
        <i class="fa-solid fa-user-gear"></i> Usuarios
      </a>
    </c:if>
  </nav>

  <div class="sidebar-bottom">
    <a href="${pageContext.request.contextPath}/logout"
       onclick="return confirm('¿Deseas cerrar sesión?')">
      <i class="fa-solid fa-right-from-bracket"></i> Cerrar sesión
    </a>
  </div>
</div>

<div class="main">
  <div class="topbar">
    <div class="topbar-left">
      <button class="hamburger" onclick="toggleSidebar()"><i class="fa-solid fa-bars"></i></button>
    </div>
    <div class="topbar-right">
      <button class="theme-toggle" id="themeToggle">
        <i id="themeIcon" class="fa-solid fa-moon"></i>
        <span id="themeText" class="theme-text">Modo Oscuro</span>
      </button>
      <div class="profile">
        <div class="avatar">
          <c:choose>
            <c:when test="${not empty __usuario}">${fn:substring(__usuario.nombre, 0, 1)}</c:when>
            <c:otherwise>U</c:otherwise>
          </c:choose>
        </div>
        <div>
          <div class="profile-name">
            <c:out value="${not empty __usuario ? __usuario.nombreCompleto : 'Usuario'}"/>
          </div>
          <div class="profile-role">${__rol}</div>
        </div>
      </div>
    </div>
  </div>

  <div class="content">
