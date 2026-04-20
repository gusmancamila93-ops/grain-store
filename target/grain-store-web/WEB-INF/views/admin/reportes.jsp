<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/WEB-INF/views/shared/header.jsp">
  <jsp:param name="titulo" value="Reportes"/>
  <jsp:param name="activePage" value="reportes"/>
</jsp:include>

<div class="page-header">
  <div class="page-header-left">
    <h1><i class="fa-solid fa-chart-bar" style="color:var(--orange);margin-right:10px;"></i>Reportes</h1>
    <p>Resumen de actividad y métricas de Grain Store</p>
  </div>
</div>

<!-- Stats principales -->
<div class="cards">
  <div class="card"><div class="card-icon green"><i class="fa-solid fa-bag-shopping"></i></div>
    <div class="card-info"><h3>Ventas Hoy</h3><p>$<fmt:formatNumber value="${totalHoy}" pattern="#,##0"/></p></div>
    <div class="card-badge">Hoy</div></div>
  <div class="card"><div class="card-icon purple"><i class="fa-solid fa-coins"></i></div>
    <div class="card-info"><h3>Ventas Mes</h3><p>$<fmt:formatNumber value="${totalMes}" pattern="#,##0"/></p></div>
    <div class="card-badge">Mes</div></div>
  <div class="card"><div class="card-icon blue"><i class="fa-solid fa-users"></i></div>
    <div class="card-info"><h3>Clientes</h3><p>${totalClientes}</p></div></div>
  <div class="card"><div class="card-icon orange"><i class="fa-solid fa-triangle-exclamation"></i></div>
    <div class="card-info"><h3>Bajo Stock</h3><p>${bajoStock}</p></div></div>
</div>

<!-- Gráfico ventas anuales -->
<div class="panel" style="padding:24px;margin-bottom:24px;">
  <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:20px;">
    <h3 style="font-size:15px;font-weight:800;color:var(--black);text-transform:uppercase;">
      <i class="fa-solid fa-chart-column" style="color:var(--orange);margin-right:8px;"></i>Ventas por Mes
    </h3>
    <span class="section-badge">Año actual</span>
  </div>
  <canvas id="reportChart" height="90"></canvas>
</div>

<!-- Inventario -->
<div class="panel">
  <div class="panel-header"><h3><i class="fa-solid fa-boxes-stacked"></i>Estado del Inventario</h3>
    <span class="section-badge">${totalProductos} productos</span></div>
  <div class="table-wrap" style="padding-top:16px;">
    <table>
      <thead><tr><th>#</th><th>Producto</th><th>Categoría</th><th>Stock</th><th>Mínimo</th><th>Estado</th></tr></thead>
      <tbody>
        <c:forEach var="p" items="${productos}" varStatus="s">
          <tr>
            <td style="color:#bbb;font-size:11px;">${s.count}</td>
            <td style="font-weight:800;"><c:out value="${p.nombre}"/></td>
            <td><c:out value="${p.categoria.nombre}"/></td>
            <td><strong><fmt:formatNumber value="${p.cantidad}" maxFractionDigits="1"/></strong> <span style="color:#aaa;font-size:11px;">${p.unidadCompra}</span></td>
            <td style="color:#aaa;"><fmt:formatNumber value="${p.stockMinimo}" maxFractionDigits="1"/> ${p.unidadCompra}</td>
            <td><span class="badge badge-${p.estadoStock}">
              <c:choose>
                <c:when test="${p.estadoStock == 'normal'}">🟢 Normal</c:when>
                <c:when test="${p.estadoStock == 'bajo'}">🟡 Bajo</c:when>
                <c:otherwise>🔴 Agotado</c:otherwise>
              </c:choose>
            </span></td>
          </tr>
        </c:forEach>
      </tbody>
    </table>
  </div>
</div>

<script>
const mData = ${mesesJson};
let rc;
function renderReport(){
  const dark=document.body.getAttribute('data-theme')==='dark';
  const tc=dark?'#e8e6e3':'#0b0b0b';
  const gc=dark?'rgba(255,255,255,.07)':'rgba(0,0,0,.06)';
  if(rc) rc.destroy();
  rc=new Chart(document.getElementById('reportChart'),{
    type:'line',
    data:{
      labels:['Ene','Feb','Mar','Abr','May','Jun','Jul','Ago','Sep','Oct','Nov','Dic'],
      datasets:[{label:'Ventas ($)',data:mData,borderColor:'#e59442',backgroundColor:'rgba(229,148,66,.1)',tension:.4,fill:true,borderWidth:2.5,pointBackgroundColor:'#e59442',pointRadius:4}]
    },
    options:{responsive:true,plugins:{legend:{display:false},tooltip:{callbacks:{label:ctx=>' $'+ctx.parsed.y.toLocaleString('es-CO')}}},
      scales:{x:{ticks:{color:tc,font:{family:'Montserrat',size:11}},grid:{color:gc}},y:{ticks:{color:tc,callback:v=>'$'+v.toLocaleString('es-CO')},grid:{color:gc}}}}
  });
}
renderReport();
document.getElementById('themeToggle').addEventListener('click',()=>setTimeout(renderReport,50));
</script>

<jsp:include page="/WEB-INF/views/shared/footer.jsp"/>
