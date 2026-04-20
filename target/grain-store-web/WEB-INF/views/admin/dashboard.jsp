<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/WEB-INF/views/shared/header.jsp">
  <jsp:param name="titulo" value="Dashboard Admin"/>
  <jsp:param name="activePage" value="dashboard"/>
</jsp:include>

<c:if test="${not empty flash}">
  <div class="flash-msg flash-success"><i class="fa-solid fa-circle-check"></i> <c:out value="${flash}"/></div>
</c:if>

<!-- WELCOME BANNER -->
<div style="background:linear-gradient(135deg,var(--lilac) 0%,#8b5cf6 60%,var(--orange) 100%);border-radius:18px;padding:30px 36px;margin-bottom:28px;display:flex;align-items:center;justify-content:space-between;gap:20px;overflow:hidden;position:relative;box-shadow:0 12px 32px rgba(177,156,217,.35);">
  <div>
    <h1 style="color:#fff;font-family:'Oswald',sans-serif;font-size:26px;font-weight:700;text-transform:uppercase;letter-spacing:1px;margin-bottom:6px;">¡Bienvenido, <c:out value="${__usuario.nombre}"/>! 👋</h1>
    <p style="color:rgba(255,255,255,.88);font-size:13px;font-weight:500;max-width:420px;line-height:1.6;">Gestiona fácilmente tu tienda de granos. Aquí tienes un resumen completo de la actividad, ventas y estado de tu inventario.</p>
    <a href="${pageContext.request.contextPath}/ventas/nueva" style="display:inline-flex;align-items:center;gap:8px;background:var(--orange);color:#fff;font-family:'Montserrat',sans-serif;font-weight:800;font-size:13px;text-transform:uppercase;padding:11px 22px;border-radius:30px;text-decoration:none;margin-top:14px;box-shadow:0 4px 14px rgba(0,0,0,.15);transition:transform .2s,background .2s;">
      <i class="fa-solid fa-plus"></i> Registrar Venta
    </a>
  </div>
  <div style="font-size:64px;opacity:.85;animation:float 3s ease-in-out infinite;flex-shrink:0;">🌾</div>
</div>
<style>@keyframes float{0%,100%{transform:translateY(0);}50%{transform:translateY(-8px);}}</style>

<!-- STAT CARDS -->
<div class="cards">
  <div class="card">
    <div class="card-icon green"><i class="fa-solid fa-bag-shopping"></i></div>
    <div class="card-info"><h3>Ventas del Día</h3>
      <p>$<fmt:formatNumber value="${ventasHoy}" pattern="#,##0"/></p>
    </div>
    <div class="card-badge">Hoy · ${cantVentasHoy} ventas</div>
  </div>
  <div class="card">
    <div class="card-icon red"><i class="fa-solid fa-triangle-exclamation"></i></div>
    <div class="card-info"><h3>Bajo Stock</h3><p>${bajoStock}</p></div>
    <div class="card-badge">Alerta</div>
  </div>
  <div class="card">
    <div class="card-icon purple"><i class="fa-solid fa-coins"></i></div>
    <div class="card-info"><h3>Ingresos Mes</h3>
      <p>$<fmt:formatNumber value="${ventasMes}" pattern="#,##0"/></p>
    </div>
    <div class="card-badge">Mes</div>
  </div>
  <div class="card">
    <div class="card-icon blue"><i class="fa-solid fa-clock"></i></div>
    <div class="card-info"><h3>Ventas Pendientes</h3><p>${ventasPendientes}</p></div>
    <div class="card-badge">Crédito</div>
  </div>
</div>

<!-- CHART + TABLA RECIENTES -->
<div style="display:grid;grid-template-columns:2fr 1fr;gap:24px;">
  <div class="panel" style="padding:24px;">
    <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:20px;">
      <h3 style="font-size:15px;font-weight:800;color:var(--black);text-transform:uppercase;"><i class="fa-solid fa-chart-column" style="color:var(--orange);margin-right:8px;"></i>Resumen de Actividad</h3>
      <span class="section-badge">Anual</span>
    </div>
    <canvas id="ventasChart" height="120"></canvas>
  </div>
  <div class="panel" style="padding:24px;">
    <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:20px;">
      <h3 style="font-size:15px;font-weight:800;color:var(--black);text-transform:uppercase;"><i class="fa-solid fa-clock-rotate-left" style="color:var(--orange);margin-right:8px;"></i>Recientes</h3>
      <span class="section-badge">Últimas 5</span>
    </div>
    <table>
      <thead><tr><th>Fecha</th><th>Cliente</th><th>Monto</th></tr></thead>
      <tbody>
        <c:choose>
          <c:when test="${empty ventasRecientes}">
            <tr><td colspan="3" style="text-align:center;color:#aaa;padding:20px;">Sin movimientos aún</td></tr>
          </c:when>
          <c:otherwise>
            <c:forEach var="v" items="${ventasRecientes}">
              <tr>
                <td>${v.fechaVentaDiaStr}</td>
                <td style="font-weight:700;"><c:out value="${v.cliente.nombre}"/></td>
                <td class="monto-cell">$<fmt:formatNumber value="${v.total}" pattern="#,##0"/></td>
              </tr>
            </c:forEach>
          </c:otherwise>
        </c:choose>
      </tbody>
    </table>
  </div>
</div>

<script>
const mesesData = ${mesesJson};
let chartInst;
function renderChart(){
  const dark = document.body.getAttribute('data-theme')==='dark';
  const tc = dark?'#e8e6e3':'#0b0b0b';
  const gc = dark?'rgba(255,255,255,.07)':'rgba(0,0,0,.06)';
  if(chartInst) chartInst.destroy();
  chartInst = new Chart(document.getElementById('ventasChart'),{
    type:'bar',
    data:{
      labels:['Ene','Feb','Mar','Abr','May','Jun','Jul','Ago','Sep','Oct','Nov','Dic'],
      datasets:[{
        label:'Ventas ($)',
        data: mesesData,
        backgroundColor: mesesData.map((_,i)=>i===new Date().getMonth()?'#e59442':'rgba(177,156,217,.65)'),
        borderRadius:8, borderSkipped:false, hoverBackgroundColor:'#ff9f43'
      }]
    },
    options:{
      responsive:true,
      plugins:{legend:{display:false},tooltip:{callbacks:{label:ctx=>' $'+ctx.parsed.y.toLocaleString('es-CO')}}},
      scales:{
        x:{ticks:{color:tc,font:{family:'Montserrat',weight:'700',size:11}},grid:{color:gc}},
        y:{ticks:{color:tc,font:{family:'Montserrat',size:11},callback:v=>'$'+v.toLocaleString('es-CO')},grid:{color:gc}}
      }
    }
  });
}
renderChart();
document.getElementById('themeToggle').addEventListener('click',()=>setTimeout(renderChart,50));
</script>

<jsp:include page="/WEB-INF/views/shared/footer.jsp"/>
