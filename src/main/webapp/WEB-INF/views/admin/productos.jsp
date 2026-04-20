<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/WEB-INF/views/shared/header.jsp">
  <jsp:param name="titulo" value="Productos"/>
  <jsp:param name="activePage" value="productos"/>
</jsp:include>

<c:if test="${not empty flash}">
  <div class="flash-msg flash-success"><i class="fa-solid fa-circle-check"></i> <c:out value="${flash}"/></div>
</c:if>
<c:if test="${not empty error}">
  <div class="flash-msg flash-error"><i class="fa-solid fa-circle-xmark"></i> <c:out value="${error}"/></div>
</c:if>

<div class="page-header">
  <div class="page-header-left">
    <h1><i class="fa-solid fa-boxes-stacked" style="color:var(--orange);margin-right:10px;"></i>Gestión de Productos</h1>
    <p>Registra, edita y administra el inventario de Grain Store</p>
  </div>
  <a href="${pageContext.request.contextPath}/productos/nuevo" class="btn btn-primary">
    <i class="fa-solid fa-plus"></i> Nuevo Producto
  </a>
</div>

<!-- Stats -->
<div class="cards" style="grid-template-columns:repeat(auto-fit,minmax(170px,1fr));margin-bottom:24px;">
  <div class="card"><div class="card-icon purple"><i class="fa-solid fa-boxes-stacked"></i></div>
    <div class="card-info"><h3>Total</h3><p>${productos.size()}</p></div></div>
  <div class="card"><div class="card-icon green"><i class="fa-solid fa-circle-check"></i></div>
    <div class="card-info"><h3>Activos</h3><p>${totalActivos}</p></div></div>
  <div class="card"><div class="card-icon orange"><i class="fa-solid fa-triangle-exclamation"></i></div>
    <div class="card-info"><h3>Bajo Stock</h3><p>${bajoStock}</p></div></div>
  <div class="card"><div class="card-icon red"><i class="fa-solid fa-ban"></i></div>
    <div class="card-info"><h3>Agotados</h3><p>${agotados}</p></div></div>
</div>

<!-- Filtros -->
<div class="panel" style="padding:16px 24px;margin-bottom:16px;">
  <form method="get" action="${pageContext.request.contextPath}/productos"
        style="display:flex;gap:10px;flex-wrap:wrap;align-items:center;">
    <div style="position:relative;flex:1;min-width:180px;">
      <i class="fa-solid fa-search" style="position:absolute;left:12px;top:50%;transform:translateY(-50%);color:var(--orange);font-size:14px;"></i>
      <input type="text" name="q" value="<c:out value='${searchTerm}'/>" placeholder="Buscar producto..."
             style="width:100%;padding:10px 14px 10px 36px;border-radius:30px;border:2px solid var(--orange);background:var(--mint);color:var(--black);font-family:'Montserrat',sans-serif;font-size:13px;font-weight:600;outline:none;">
    </div>
    <select name="catId" class="form-control" style="width:auto;min-width:160px;">
      <option value="0">Todas las categorías</option>
      <c:forEach var="cat" items="${categorias}">
        <option value="${cat.id}" ${catSelId == cat.id ? 'selected' : ''}><c:out value="${cat.nombre}"/></option>
      </c:forEach>
    </select>
    <button type="submit" class="btn btn-primary" style="padding:10px 20px;">
      <i class="fa-solid fa-search"></i> Buscar
    </button>
    <a href="${pageContext.request.contextPath}/productos" class="btn btn-secondary" style="padding:10px 16px;">
      <i class="fa-solid fa-xmark"></i> Limpiar
    </a>
  </form>
</div>

<!-- Tabla -->
<div class="panel">
  <div class="panel-header" style="padding-bottom:16px;">
    <h3><i class="fa-solid fa-list"></i>Lista de Productos</h3>
    <span class="section-badge">${productos.size()} registros</span>
  </div>
  <div class="table-wrap">
    <c:choose>
      <c:when test="${empty productos}">
        <div class="empty-state"><i class="fa-solid fa-box-open"></i>No hay productos. ¡Agrega el primero!</div>
      </c:when>
      <c:otherwise>
        <table>
          <thead>
            <tr><th>#</th><th>Producto</th><th>Categoría</th><th>Stock</th><th>Precio base</th><th>Estado</th><th>Acciones</th></tr>
          </thead>
          <tbody>
            <c:forEach var="p" items="${productos}" varStatus="s">
              <tr>
                <td style="color:#aaa;font-weight:700;">${s.count}</td>
                <td style="font-weight:800;"><c:out value="${p.nombre}"/></td>
                <td><c:out value="${p.categoria.nombre}"/></td>
                <td><strong><fmt:formatNumber value="${p.cantidad}" maxFractionDigits="1"/></strong> <span style="color:#aaa;font-size:11px;">${p.unidadCompra}</span></td>
                <td class="monto-cell">
                  <c:if test="${not empty p.precioBase and p.precioBase > 0}">
                    $<fmt:formatNumber value="${p.precioBase}" pattern="#,##0"/>/<c:out value="${p.unidadBase}"/>
                  </c:if>
                </td>
                <td>
                  <span class="badge badge-${p.estadoStock}">
                    <c:choose>
                      <c:when test="${p.estadoStock == 'normal'}">🟢 Normal</c:when>
                      <c:when test="${p.estadoStock == 'bajo'}">🟡 Bajo</c:when>
                      <c:otherwise>🔴 Agotado</c:otherwise>
                    </c:choose>
                  </span>
                </td>
                <td>
                  <div style="display:flex;gap:6px;">
                    <a href="${pageContext.request.contextPath}/productos/editar?id=${p.id}" class="btn-icon btn-edit" title="Editar">
                      <i class="fa-solid fa-pen"></i>
                    </a>
                    <form method="post" action="${pageContext.request.contextPath}/productos/eliminar" style="display:inline;"
                          onsubmit="return confirm('¿Desactivar este producto?')">
                      <input type="hidden" name="id" value="${p.id}">
                      <button type="submit" class="btn-icon btn-delete" title="Desactivar"><i class="fa-solid fa-trash"></i></button>
                    </form>
                  </div>
                </td>
              </tr>
            </c:forEach>
          </tbody>
        </table>
      </c:otherwise>
    </c:choose>
  </div>
</div>

<jsp:include page="/WEB-INF/views/shared/footer.jsp"/>
