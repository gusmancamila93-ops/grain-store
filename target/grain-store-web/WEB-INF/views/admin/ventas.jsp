<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/WEB-INF/views/shared/header.jsp">
  <jsp:param name="titulo" value="Panel de Ventas"/>
  <jsp:param name="activePage" value="ventas"/>
</jsp:include>

<c:if test="${not empty flash}">
  <div class="flash-msg flash-success"><i class="fa-solid fa-circle-check"></i> <c:out value="${flash}"/></div>
</c:if>

<div class="page-header">
  <div class="page-header-left">
    <h1><i class="fa-solid fa-chart-line" style="color:var(--orange);margin-right:10px;"></i>Panel de Ventas</h1>
    <p>Registro y seguimiento de ventas · Grain Store</p>
  </div>
  <div style="display:flex;gap:10px;flex-wrap:wrap;">
    <a href="${pageContext.request.contextPath}/ventas/nueva" class="btn btn-primary">
      <i class="fa-solid fa-plus"></i> Nueva Venta
    </a>
  </div>
</div>

<!-- Stats -->
<div class="cards" style="grid-template-columns:repeat(auto-fit,minmax(200px,1fr));margin-bottom:24px;">
  <div class="card"><div class="card-icon green"><i class="fa-solid fa-bag-shopping"></i></div>
    <div class="card-info"><h3>Ventas del Día</h3><p>$<fmt:formatNumber value="${totalHoy}" pattern="#,##0"/></p></div>
    <div class="card-badge">Hoy</div></div>
  <div class="card"><div class="card-icon blue"><i class="fa-solid fa-users"></i></div>
    <div class="card-info"><h3>Clientes Activos</h3><p>${totalClientes}</p></div>
    <div class="card-badge">Total</div></div>
  <div class="card"><div class="card-icon orange"><i class="fa-solid fa-clock"></i></div>
    <div class="card-info"><h3>Pendientes</h3><p>${ventasPendientes}</p></div>
    <div class="card-badge">Crédito</div></div>
</div>

<!-- Tabla ventas -->
<div class="panel">
  <div class="panel-header">
    <h3><i class="fa-solid fa-clock-rotate-left"></i>Historial de Ventas</h3>
    <span class="section-badge">${ventas.size()} registros</span>
  </div>
  <div class="table-wrap" style="padding-top:16px;">
    <c:choose>
      <c:when test="${empty ventas}">
        <div class="empty-state"><i class="fa-solid fa-inbox"></i>Sin ventas registradas aún.</div>
      </c:when>
      <c:otherwise>
        <table>
          <thead>
            <tr><th>#</th><th>Fecha</th><th>Cliente</th><th>Productos</th><th>Tipo</th>
              <th>Total</th><th>Abono</th><th>Estado</th><th>Vendedor</th></tr>
          </thead>
          <tbody>
            <c:forEach var="v" items="${ventas}" varStatus="s">
              <tr>
                <td style="color:#bbb;font-size:11px;font-weight:700;">${s.count}</td>
                <td>${v.fechaVentaStr}</td>
                <td style="font-weight:700;"><c:out value="${v.cliente.nombre}"/></td>
                <td>
                  <c:forEach var="d" items="${v.detalles}" varStatus="ds">
                    <c:out value="${d.producto.nombre}"/>
                    <c:if test="${!ds.last}">, </c:if>
                  </c:forEach>
                </td>
                <td><span class="badge badge-${v.tipoVenta}">
                  <c:choose>
                    <c:when test="${v.tipoVenta == 'contado'}">💵 Contado</c:when>
                    <c:otherwise>🕐 Fiada</c:otherwise>
                  </c:choose>
                </span></td>
                <td class="monto-cell">$<fmt:formatNumber value="${v.total}" pattern="#,##0"/></td>
                <td>
                  <c:if test="${v.tipoVenta == 'credito' and v.abonoInicial > 0}">
                    <span style="color:#27ae60;font-weight:700;">$<fmt:formatNumber value="${v.abonoInicial}" pattern="#,##0"/></span>
                  </c:if>
                  <c:if test="${v.tipoVenta == 'contado'}"><span style="color:#ddd;">—</span></c:if>
                </td>
                <td><span class="badge badge-${v.estado}">
                  <c:choose>
                    <c:when test="${v.estado == 'pagado'}">✅ Pagado</c:when>
                    <c:when test="${v.estado == 'pendiente'}">⏳ Pendiente</c:when>
                    <c:otherwise>❌ Anulado</c:otherwise>
                  </c:choose>
                </span></td>
                <td style="font-size:12px;">
                  <c:choose>
                    <c:when test="${not empty v.vendedor}"><c:out value="${v.vendedor.nombre}"/></c:when>
                    <c:otherwise><span style="color:#aaa;">—</span></c:otherwise>
                  </c:choose>
                </td>
              </tr>
              <!-- Fila abono si hay deuda pendiente -->
              <c:if test="${v.estado == 'pendiente'}">
                <tr style="background:rgba(229,148,66,.04);">
                  <td colspan="9" style="padding:6px 14px;">
                    <form method="post" action="${pageContext.request.contextPath}/ventas/abono"
                          style="display:flex;align-items:center;gap:10px;flex-wrap:wrap;">
                      <input type="hidden" name="ventaId" value="${v.id}">
                      <span style="font-size:11px;font-weight:700;color:#e74c3c;">
                        Deuda restante: $<fmt:formatNumber value="${v.deudaRestante}" pattern="#,##0"/>
                      </span>
                      <input type="number" name="monto" placeholder="Monto abono" step="0.01" min="1"
                             style="padding:6px 10px;border-radius:8px;border:2px solid var(--orange);background:var(--mint);color:var(--black);font-size:12px;font-family:'Montserrat',sans-serif;width:140px;">
                      <input type="date" name="fecha" class="fechaAbono"
                             style="padding:6px 10px;border-radius:8px;border:2px solid rgba(177,156,217,.3);background:var(--mint);color:var(--black);font-size:12px;">
                      <button type="submit" class="btn btn-primary" style="padding:7px 14px;font-size:11px;">
                        <i class="fa-solid fa-plus"></i> Abonar
                      </button>
                    </form>
                  </td>
                </tr>
              </c:if>
            </c:forEach>
          </tbody>
        </table>
      </c:otherwise>
    </c:choose>
  </div>
</div>

<script>
document.querySelectorAll(".fechaAbono").forEach(function(el){
  var hoy=new Date().toISOString().split("T")[0];
  el.setAttribute("type","date");
  el.value=hoy;
});
</script>
<jsp:include page="/WEB-INF/views/shared/footer.jsp"/>
