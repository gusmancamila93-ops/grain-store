<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/WEB-INF/views/shared/header.jsp">
  <jsp:param name="titulo" value="${empty producto ? 'Nuevo Producto' : 'Editar Producto'}"/>
  <jsp:param name="activePage" value="productos"/>
</jsp:include>

<div class="page-header">
  <div class="page-header-left">
    <h1><i class="fa-solid fa-${empty producto ? 'plus' : 'pen'}" style="color:var(--orange);margin-right:10px;"></i>
      ${empty producto ? 'Registrar Producto' : 'Editar Producto'}
    </h1>
  </div>
  <a href="${pageContext.request.contextPath}/productos" class="btn btn-secondary">
    <i class="fa-solid fa-arrow-left"></i> Volver
  </a>
</div>

<c:if test="${not empty error}">
  <div class="flash-msg flash-error"><i class="fa-solid fa-circle-xmark"></i> <c:out value="${error}"/></div>
</c:if>

<div class="card-box" style="max-width:800px;">
  <div class="card-box-header">
    <div class="box-icon"><i class="fa-solid fa-boxes-stacked"></i></div>
    <h2>${empty producto ? 'Nuevo Producto' : 'Editar Producto'}</h2>
  </div>

  <form method="post" action="${pageContext.request.contextPath}/productos/${empty producto ? 'nuevo' : 'editar'}">
    <c:if test="${not empty producto}">
      <input type="hidden" name="id" value="${producto.id}">
    </c:if>

    <div class="form-row" style="margin-bottom:14px;">
      <div class="form-group">
        <label>Nombre del Producto *</label>
        <input type="text" name="nombre" class="form-control" placeholder="Ej: Arroz Diana"
               value="<c:out value='${producto.nombre}'/>" required>
      </div>
      <div class="form-group">
        <label>Categoría *</label>
        <select name="categoriaId" class="form-control" required>
          <option value="">Seleccionar...</option>
          <c:forEach var="cat" items="${categorias}">
            <option value="${cat.id}" ${not empty producto and producto.categoria.id == cat.id ? 'selected' : ''}>
              <c:out value="${cat.nombre}"/>
            </option>
          </c:forEach>
        </select>
      </div>
    </div>

    <div class="form-group" style="margin-bottom:14px;">
      <label>Descripción</label>
      <input type="text" name="descripcion" class="form-control" placeholder="Descripción opcional"
             value="<c:out value='${producto.descripcion}'/>">
    </div>

    <div class="form-row" style="margin-bottom:14px;">
      <div class="form-group">
        <label>Unidad de compra *</label>
        <select name="unidadCompra" class="form-control" required>
          <option value="">Seleccionar...</option>
          <option value="arroba"  ${producto.unidadCompra == 'arroba'  ? 'selected' : ''}>arroba</option>
          <option value="libra"   ${producto.unidadCompra == 'libra'   ? 'selected' : ''}>libra</option>
          <option value="kilo"    ${producto.unidadCompra == 'kilo'    ? 'selected' : ''}>kilo</option>
          <option value="bulto"   ${producto.unidadCompra == 'bulto'   ? 'selected' : ''}>bulto</option>
          <option value="unidad"  ${producto.unidadCompra == 'unidad'  ? 'selected' : ''}>unidad</option>
          <option value="docena"  ${producto.unidadCompra == 'docena'  ? 'selected' : ''}>docena</option>
          <option value="caja"    ${producto.unidadCompra == 'caja'    ? 'selected' : ''}>caja</option>
          <option value="litro"   ${producto.unidadCompra == 'litro'   ? 'selected' : ''}>litro</option>
        </select>
      </div>
      <div class="form-group">
        <label>Cantidad en stock *</label>
        <input type="number" name="cantidad" class="form-control" step="0.001" min="0"
               placeholder="0" value="${producto.cantidad}" required>
      </div>
    </div>

    <div class="form-group" style="margin-bottom:14px;">
      <label>Stock mínimo (alerta)</label>
      <input type="number" name="minimo" class="form-control" step="0.001" min="0"
             placeholder="0" value="${producto.stockMinimo}" style="max-width:200px;">
    </div>

    <hr style="border:none;border-top:2px dashed rgba(177,156,217,.3);margin:18px 0;">
    <p style="font-size:10px;font-weight:800;text-transform:uppercase;color:var(--orange);letter-spacing:1px;margin-bottom:12px;">
      <i class="fa-solid fa-tags"></i> Precios de venta (deja en blanco los que no aplican)
    </p>

    <div class="form-row" style="margin-bottom:10px;">
      <div class="form-group"><label>Precio × Arroba</label>
        <input type="number" name="precioArroba" class="form-control" step="0.01" min="0" placeholder="$0" value="${producto.precioArroba}"></div>
      <div class="form-group"><label>Precio × Libra</label>
        <input type="number" name="precioLibra"  class="form-control" step="0.01" min="0" placeholder="$0" value="${producto.precioLibra}"></div>
    </div>
    <div class="form-row" style="margin-bottom:10px;">
      <div class="form-group"><label>Precio × Kilo</label>
        <input type="number" name="precioKilo"   class="form-control" step="0.01" min="0" placeholder="$0" value="${producto.precioKilo}"></div>
      <div class="form-group"><label>Precio × Unidad</label>
        <input type="number" name="precioUnidad" class="form-control" step="0.01" min="0" placeholder="$0" value="${producto.precioUnidad}"></div>
    </div>
    <div class="form-row" style="margin-bottom:10px;">
      <div class="form-group"><label>Precio × Docena</label>
        <input type="number" name="precioDocena" class="form-control" step="0.01" min="0" placeholder="$0" value="${producto.precioDocena}"></div>
      <div class="form-group"><label>Precio × Decena</label>
        <input type="number" name="precioDecena" class="form-control" step="0.01" min="0" placeholder="$0" value="${producto.precioDecena}"></div>
    </div>
    <div class="form-row" style="margin-bottom:10px;">
      <div class="form-group"><label>Precio × Bulto</label>
        <input type="number" name="precioBulto"  class="form-control" step="0.01" min="0" placeholder="$0" value="${producto.precioBulto}"></div>
      <div class="form-group"><label>Precio × Litro</label>
        <input type="number" name="precioLitro"  class="form-control" step="0.01" min="0" placeholder="$0" value="${producto.precioLitro}"></div>
    </div>
    <div class="form-row" style="margin-bottom:14px;">
      <div class="form-group"><label>Precio × Paquete (dulcería)</label>
        <input type="number" name="precioPaquete" class="form-control" step="0.01" min="0" placeholder="$0" value="${producto.precioPaquete}"></div>
      <div class="form-group"><label>Dulces por paquete</label>
        <input type="number" name="dulcesPaquete" class="form-control" min="0" placeholder="0" value="${producto.dulcesPaquete}"></div>
    </div>

    <c:if test="${not empty producto}">
      <div class="form-group" style="margin-bottom:14px;">
        <label style="display:flex;align-items:center;gap:8px;cursor:pointer;">
          <input type="checkbox" name="activo" value="true" ${producto.activo ? 'checked' : ''}
                 style="width:18px;height:18px;cursor:pointer;">
          Producto activo
        </label>
      </div>
    </c:if>

    <button type="submit" style="width:100%;padding:13px;border-radius:30px;border:none;background:linear-gradient(135deg,var(--orange),#ffab5c);color:#fff;font-family:'Montserrat',sans-serif;font-weight:800;font-size:14px;text-transform:uppercase;cursor:pointer;box-shadow:0 4px 14px rgba(229,148,66,.3);">
      <i class="fa-solid fa-floppy-disk"></i>&nbsp;Guardar Producto
    </button>
  </form>
</div>

<jsp:include page="/WEB-INF/views/shared/footer.jsp"/>
