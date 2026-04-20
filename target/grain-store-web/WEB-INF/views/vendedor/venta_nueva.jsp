<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/WEB-INF/views/shared/header.jsp">
  <jsp:param name="titulo" value="Nueva Venta"/>
  <jsp:param name="activePage" value="ventas"/>
</jsp:include>

<c:if test="${not empty error}">
  <div class="flash-msg flash-error"><i class="fa-solid fa-circle-xmark"></i> <c:out value="${error}"/></div>
</c:if>

<div class="page-header">
  <div class="page-header-left">
    <h1><i class="fa-solid fa-plus" style="color:var(--orange);margin-right:10px;"></i>Registrar Venta</h1>
  </div>
  <a href="${pageContext.request.contextPath}/ventas" class="btn btn-secondary">
    <i class="fa-solid fa-arrow-left"></i> Volver
  </a>
</div>

<div style="display:grid;grid-template-columns:1fr 360px;gap:24px;align-items:start;">

  <!-- FORMULARIO -->
  <div class="card-box">
    <form id="ventaForm" method="post" action="${pageContext.request.contextPath}/ventas/registrar">

      <div class="form-row" style="margin-bottom:14px;">
        <div class="form-group">
          <label>Cliente *</label>
          <select name="clienteId" class="form-control" required>
            <option value="">Seleccionar cliente...</option>
            <c:forEach var="cl" items="${clientes}">
              <option value="${cl.id}"><c:out value="${cl.nombre}"/></option>
            </c:forEach>
          </select>
        </div>
        <div class="form-group">
          <label>Tipo de venta</label>
          <select name="tipoVenta" id="tipoVenta" class="form-control" onchange="toggleAbono()">
            <option value="contado">Contado</option>
            <option value="credito">Fiada / Credito</option>
          </select>
        </div>
      </div>

      <div class="form-group" id="abonoField" style="display:none;margin-bottom:14px;">
        <label>Abono inicial (COP)</label>
        <input type="number" name="abonoInicial" class="form-control" step="0.01" min="0" placeholder="0">
        <small style="color:#aaa;font-size:11px;">Deja en 0 si no hay abono aun.</small>
      </div>

      <hr style="border:none;border-top:2px dashed rgba(177,156,217,.3);margin:16px 0;">
      <p style="font-size:10px;font-weight:800;color:var(--orange);text-transform:uppercase;letter-spacing:1px;margin-bottom:12px;">
        <i class="fa-solid fa-boxes-stacked"></i> Productos
      </p>

      <div id="productosContainer"></div>

      <button type="button" onclick="agregarProducto(null,null,null)"
              style="display:flex;align-items:center;gap:8px;padding:9px 18px;border-radius:30px;border:2px dashed rgba(177,156,217,.4);background:transparent;color:var(--black);font-family:'Montserrat',sans-serif;font-size:12px;font-weight:700;cursor:pointer;margin-bottom:16px;">
        <i class="fa-solid fa-plus" style="color:var(--orange);"></i> Agregar producto
      </button>

      <div style="background:rgba(229,148,66,.08);border:2px solid rgba(229,148,66,.2);border-radius:12px;padding:16px;margin-bottom:16px;">
        <div style="display:flex;justify-content:space-between;align-items:center;">
          <span style="font-weight:800;font-size:14px;color:var(--black);">TOTAL:</span>
          <span id="totalDisplay" style="font-family:'Oswald',sans-serif;font-size:24px;font-weight:700;color:var(--orange);">$0</span>
        </div>
      </div>

      <button type="submit" style="width:100%;padding:13px;border-radius:30px;border:none;background:linear-gradient(135deg,var(--orange),#ffab5c);color:#fff;font-family:'Montserrat',sans-serif;font-weight:800;font-size:14px;text-transform:uppercase;cursor:pointer;">
        <i class="fa-solid fa-floppy-disk"></i> Registrar Venta
      </button>
    </form>
  </div>

  <!-- CATALOGO RAPIDO -->
  <div class="card-box">
    <div class="card-box-header">
      <div class="box-icon"><i class="fa-solid fa-boxes-stacked"></i></div>
      <h2>Catalogo Rapido</h2>
    </div>
    <div style="display:flex;flex-direction:column;gap:8px;max-height:500px;overflow-y:auto;">
      <c:forEach var="p" items="${productos}">
        <div class="catalogo-item"
             data-id="${p.id}"
             data-nombre='<c:out value="${p.nombre}" escapeXml="true"/>'
             data-pres="${empty p.precioLibra ? (empty p.precioKilo ? 'unidad' : 'kilo') : 'libra'}"
             style="border:2px solid rgba(177,156,217,.25);border-radius:10px;padding:10px 12px;cursor:pointer;"
             onmouseover="this.style.borderColor='var(--orange)'"
             onmouseout="this.style.borderColor='rgba(177,156,217,.25)'"
             onclick="agregarDesdeClick(this)">
          <div style="font-weight:800;font-size:13px;color:var(--black);"><c:out value="${p.nombre}"/></div>
          <div style="font-size:11px;color:#aaa;margin-top:2px;">
            Stock: <fmt:formatNumber value="${p.cantidad}" maxFractionDigits="1"/>
            <c:out value=" ${p.unidadCompra}"/>
            &nbsp;|&nbsp;
            <span style="color:var(--orange);font-weight:700;">
              $<fmt:formatNumber value="${p.precioBase}" pattern="#,##0"/>
              /<c:out value="${p.unidadBase}"/>
            </span>
          </div>
        </div>
      </c:forEach>
    </div>
  </div>
</div>

<!-- Datos JSON seguros para JavaScript -->
<script id="datosProductos" type="application/json">
[
<c:forEach var="p" items="${productos}" varStatus="st">
  {
    "id": "${p.id}",
    "nombre": "${fn:replace(p.nombre, '"', '\\"')}",
    "arroba":  "<c:out value='${p.precioArroba}'/>",
    "libra":   "<c:out value='${p.precioLibra}'/>",
    "kilo":    "<c:out value='${p.precioKilo}'/>",
    "unidad":  "<c:out value='${p.precioUnidad}'/>",
    "docena":  "<c:out value='${p.precioDocena}'/>",
    "decena":  "<c:out value='${p.precioDecena}'/>",
    "bulto":   "<c:out value='${p.precioBulto}'/>",
    "litro":   "<c:out value='${p.precioLitro}'/>",
    "paquete": "<c:out value='${p.precioPaquete}'/>"
  }<c:if test="${!st.last}">,</c:if>
</c:forEach>
]
</script>

<script>
// Cargar datos desde JSON embebido (sin expresiones EL en atributos JS)
var rawData = JSON.parse(document.getElementById('datosProductos').textContent);
var productosData = {};
rawData.forEach(function(p) {
  productosData[p.id] = {
    id: p.id,
    nombre: p.nombre,
    precios: {
      arroba:  p.arroba  !== '' ? parseFloat(p.arroba)  : null,
      libra:   p.libra   !== '' ? parseFloat(p.libra)   : null,
      kilo:    p.kilo    !== '' ? parseFloat(p.kilo)    : null,
      unidad:  p.unidad  !== '' ? parseFloat(p.unidad)  : null,
      docena:  p.docena  !== '' ? parseFloat(p.docena)  : null,
      decena:  p.decena  !== '' ? parseFloat(p.decena)  : null,
      bulto:   p.bulto   !== '' ? parseFloat(p.bulto)   : null,
      litro:   p.litro   !== '' ? parseFloat(p.litro)   : null,
      paquete: p.paquete !== '' ? parseFloat(p.paquete) : null
    }
  };
});

var rowCount = 0;
var presOptions = ['arroba','libra','kilo','unidad','docena','decena','bulto','litro','paquete'];

function agregarDesdeClick(el) {
  var pid  = el.getAttribute('data-id');
  var ppres= el.getAttribute('data-pres');
  agregarProducto(pid, ppres, null);
}

function agregarProducto(pid, ppres, pprecio) {
  var cont = document.getElementById('productosContainer');
  var idx  = rowCount++;
  var row  = document.createElement('div');
  row.id   = 'row_' + idx;
  row.style.cssText = 'border:2px solid rgba(177,156,217,.3);border-radius:12px;padding:12px 14px;margin-bottom:10px;';

  var selectOpts = '<option value="">Seleccionar...</option>';
  Object.keys(productosData).forEach(function(key) {
    var p   = productosData[key];
    var sel = (pid && String(p.id) === String(pid)) ? ' selected' : '';
    selectOpts += '<option value="' + p.id + '"' + sel + '>' + p.nombre + '</option>';
  });

  var presOpts = '';
  presOptions.forEach(function(pr) {
    var sel = ppres === pr ? ' selected' : '';
    presOpts += '<option value="' + pr + '"' + sel + '>' + pr + '</option>';
  });

  row.innerHTML =
    '<div style="display:grid;grid-template-columns:2fr 1fr 1fr auto;gap:8px;align-items:end;">' +
      '<div><label style="font-size:10px;font-weight:800;color:#888;text-transform:uppercase;">Producto</label>' +
        '<select name="productoId" class="form-control" onchange="onProductoChange(' + idx + ')" required>' +
          selectOpts + '</select></div>' +
      '<div><label style="font-size:10px;font-weight:800;color:#888;text-transform:uppercase;">Presentacion</label>' +
        '<select name="presentacion" id="pres_' + idx + '" class="form-control" onchange="calcTotal()">' +
          presOpts + '</select></div>' +
      '<div><label style="font-size:10px;font-weight:800;color:#888;text-transform:uppercase;">Cantidad</label>' +
        '<input type="number" name="cantidad" id="cant_' + idx + '" class="form-control" ' +
               'step="0.01" min="0.01" value="1" oninput="calcTotal()" required></div>' +
      '<button type="button" onclick="quitarRow(' + idx + ')" class="btn-icon btn-delete">' +
        '<i class="fa-solid fa-trash"></i></button>' +
    '</div>' +
    '<div id="info_' + idx + '" style="font-size:11px;color:var(--orange);font-weight:700;margin-top:5px;"></div>';

  cont.appendChild(row);
  if (pid) onProductoChange(idx);
  calcTotal();
}

function onProductoChange(idx) {
  var sel   = document.querySelector('#row_' + idx + ' select[name="productoId"]');
  var pid   = sel ? sel.value : null;
  var info  = document.getElementById('info_' + idx);
  if (!pid || !productosData[pid]) { if (info) info.textContent = ''; return; }
  var pres  = document.getElementById('pres_' + idx).value;
  var precio= productosData[pid].precios[pres];
  if (info) {
    info.textContent = precio
      ? 'Precio: $' + Number(precio).toLocaleString('es-CO') + ' x ' + pres
      : 'Sin precio para esta presentacion';
  }
  calcTotal();
}

function quitarRow(idx) {
  var r = document.getElementById('row_' + idx);
  if (r) r.remove();
  calcTotal();
}

function calcTotal() {
  var total = 0;
  document.querySelectorAll('#productosContainer > div').forEach(function(row) {
    var sel  = row.querySelector('select[name="productoId"]');
    var pres = row.querySelector('select[name="presentacion"]');
    var cant = row.querySelector('input[name="cantidad"]');
    if (!sel || !pres || !cant) return;
    var pid  = sel.value;
    if (!pid || !productosData[pid]) return;
    var precio = productosData[pid].precios[pres.value] || 0;
    total += (precio * (parseFloat(cant.value) || 0));
  });
  document.getElementById('totalDisplay').textContent =
    '$' + Math.round(total).toLocaleString('es-CO');
}

function toggleAbono() {
  var v = document.getElementById('tipoVenta').value;
  document.getElementById('abonoField').style.display = (v === 'credito') ? 'block' : 'none';
}

agregarProducto(null, 'libra', null);
</script>

<jsp:include page="/WEB-INF/views/shared/footer.jsp"/>
