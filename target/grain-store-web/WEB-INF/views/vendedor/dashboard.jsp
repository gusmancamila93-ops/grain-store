<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/WEB-INF/views/shared/header.jsp">
  <jsp:param name="titulo" value="Dashboard Vendedor"/>
  <jsp:param name="activePage" value="dashboard"/>
</jsp:include>
<c:if test="${not empty flash}"><div class="flash-msg flash-success"><i class="fa-solid fa-circle-check"></i> <c:out value="${flash}"/></div></c:if>
<div style="background:linear-gradient(135deg,var(--lilac) 0%,#27ae60 100%);border-radius:18px;padding:28px 32px;margin-bottom:28px;display:flex;align-items:center;justify-content:space-between;gap:20px;box-shadow:0 12px 32px rgba(177,156,217,.35);">
  <div>
    <h1 style="color:#fff;font-family:'Oswald',sans-serif;font-size:24px;font-weight:700;text-transform:uppercase;margin-bottom:6px;">¡Hola, <c:out value="${__usuario.nombre}"/>! 👋</h1>
    <p style="color:rgba(255,255,255,.88);font-size:13px;font-weight:500;line-height:1.6;">Panel de Vendedor · Grain Store</p>
    <a href="${pageContext.request.contextPath}/ventas/nueva" class="btn btn-primary" style="margin-top:12px;">
      <i class="fa-solid fa-plus"></i> Registrar Venta
    </a>
  </div>
  <div style="font-size:56px;opacity:.8;">💼</div>
</div>
<div class="cards">
  <div class="card"><div class="card-icon green"><i class="fa-solid fa-bag-shopping"></i></div>
    <div class="card-info"><h3>Ventas del Día</h3><p>$<fmt:formatNumber value="${ventasHoy}" pattern="#,##0"/></p></div>
    <div class="card-badge">Hoy</div></div>
  <div class="card"><div class="card-icon blue"><i class="fa-solid fa-users"></i></div>
    <div class="card-info"><h3>Clientes</h3><p>${totalClientes}</p></div></div>
  <div class="card"><div class="card-icon orange"><i class="fa-solid fa-clock"></i></div>
    <div class="card-info"><h3>Pendientes</h3><p>${ventasPendientes}</p></div></div>
</div>
<jsp:include page="/WEB-INF/views/shared/footer.jsp"/>
