<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<jsp:include page="/WEB-INF/views/shared/header.jsp">
  <jsp:param name="titulo" value="Clientes"/>
  <jsp:param name="activePage" value="clientes"/>
</jsp:include>

<c:if test="${not empty flash}"><div class="flash-msg flash-success"><i class="fa-solid fa-circle-check"></i> <c:out value="${flash}"/></div></c:if>
<c:if test="${not empty error}"><div class="flash-msg flash-error"><i class="fa-solid fa-circle-xmark"></i> <c:out value="${error}"/></div></c:if>

<div class="page-header">
  <div class="page-header-left">
    <h1><i class="fa-solid fa-users" style="color:var(--orange);margin-right:10px;"></i>Gestión de Clientes</h1>
    <p>Agrega, edita y administra los clientes · Grain Store</p>
  </div>
  <button onclick="openModal('modalCliente')" class="btn btn-primary">
    <i class="fa-solid fa-user-plus"></i> Nuevo Cliente
  </button>
</div>

<!-- Stats -->
<div class="cards" style="grid-template-columns:repeat(auto-fit,minmax(150px,1fr));margin-bottom:24px;">
  <div class="card"><div class="card-icon purple"><i class="fa-solid fa-users"></i></div>
    <div class="card-info"><h3>Total</h3><p>${totalClientes}</p></div></div>
  <div class="card"><div class="card-icon green"><i class="fa-solid fa-circle-check"></i></div>
    <div class="card-info"><h3>Activos</h3><p>${activos}</p></div></div>
  <div class="card"><div class="card-icon red"><i class="fa-solid fa-ban"></i></div>
    <div class="card-info"><h3>Inactivos</h3><p>${inactivos}</p></div></div>
</div>

<!-- Filtro búsqueda -->
<div class="panel" style="padding:14px 24px;margin-bottom:16px;">
  <form method="get" action="${pageContext.request.contextPath}/clientes" style="display:flex;gap:10px;align-items:center;">
    <div style="position:relative;flex:1;max-width:360px;">
      <i class="fa-solid fa-search" style="position:absolute;left:12px;top:50%;transform:translateY(-50%);color:var(--orange);font-size:13px;"></i>
      <input type="text" name="q" value="<c:out value='${searchTerm}'/>" placeholder="Buscar por nombre, teléfono o correo..."
             style="width:100%;padding:10px 14px 10px 36px;border-radius:12px;border:2px solid rgba(177,156,217,.35);background:var(--mint);color:var(--black);font-family:'Montserrat',sans-serif;font-size:13px;font-weight:600;outline:none;">
    </div>
    <button type="submit" class="btn btn-primary" style="padding:10px 18px;"><i class="fa-solid fa-search"></i> Buscar</button>
    <a href="${pageContext.request.contextPath}/clientes" class="btn btn-secondary" style="padding:10px 14px;"><i class="fa-solid fa-xmark"></i></a>
  </form>
</div>

<!-- Tabla -->
<div class="panel">
  <div class="panel-header"><h3><i class="fa-solid fa-list"></i>Lista de Clientes</h3>
    <span class="section-badge">${clientes.size()} registros</span></div>
  <div class="table-wrap" style="padding-top:16px;">
    <c:choose>
      <c:when test="${empty clientes}">
        <div class="empty-state"><i class="fa-solid fa-users-slash"></i>No hay clientes registrados aún.</div>
      </c:when>
      <c:otherwise>
        <table>
          <thead><tr><th>#</th><th>Cliente</th><th>Teléfono</th><th>Correo</th><th>Tipo</th><th>Estado</th><th>Registrado</th><th style="text-align:center;">Acciones</th></tr></thead>
          <tbody>
            <c:forEach var="cl" items="${clientes}" varStatus="s">
              <tr style="${cl.activo ? '' : 'opacity:.45;'}">
                <td style="color:#bbb;font-size:11px;font-weight:700;">${s.count}</td>
                <td>
                  <div style="display:flex;align-items:center;gap:10px;">
                    <div style="width:34px;height:34px;border-radius:50%;background:var(--lilac);display:flex;align-items:center;justify-content:center;color:#fff;font-weight:900;font-size:13px;flex-shrink:0;">${cl.inicial}</div>
                    <div>
                      <div style="font-weight:700;color:var(--black);"><c:out value="${cl.nombre}"/></div>
                      <c:if test="${not empty cl.notas}"><div style="font-size:11px;color:#bbb;"><c:out value="${cl.notas}"/></div></c:if>
                    </div>
                  </div>
                </td>
                <td>${not empty cl.telefono ? cl.telefono : '<span style="color:#ddd;">—</span>'}</td>
                <td>${not empty cl.correo ? cl.correo : '<span style="color:#ddd;">—</span>'}</td>
                <td><span class="badge badge-${cl.tipo}"><c:out value="${cl.tipo}"/></span></td>
                <td>
                  <span class="badge" style="${cl.activo ? 'background:rgba(39,174,96,.12);color:#27ae60;' : 'background:rgba(100,100,100,.12);color:#888;'}">
                    ${cl.activo ? '✅ Activo' : '🚫 Inactivo'}
                  </span>
                </td>
                <td style="font-size:12px;color:#aaa;">${cl.fechaRegistroStr}</td>
                <td>
                  <div style="display:flex;gap:6px;justify-content:center;">
                    <button onclick="editarCliente(${cl.id},'<c:out value="${cl.nombre}" escapeXml="true"/>','<c:out value="${cl.telefono}" escapeXml="true"/>','<c:out value="${cl.correo}" escapeXml="true"/>','<c:out value="${cl.tipo}" escapeXml="true"/>','<c:out value="${cl.direccion}" escapeXml="true"/>','<c:out value="${cl.notas}" escapeXml="true"/>')"
                            class="btn-icon btn-edit" title="Editar"><i class="fa-solid fa-pen"></i></button>
                    <form method="post" action="${pageContext.request.contextPath}/clientes/toggle" style="display:inline;">
                      <input type="hidden" name="id" value="${cl.id}">
                      <button type="submit" class="btn-icon" style="background:rgba(100,100,100,.1);color:#888;" title="${cl.activo ? 'Desactivar' : 'Activar'}">
                        <i class="fa-solid fa-${cl.activo ? 'ban' : 'circle-check'}"></i>
                      </button>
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

<!-- MODAL CLIENTE -->
<div class="modal-overlay" id="modalCliente">
  <div class="modal">
    <div class="modal-header">
      <h3 id="modalClienteTitulo">Nuevo Cliente</h3>
      <button class="modal-close" onclick="closeModal('modalCliente')">✕</button>
    </div>
    <form id="formCliente" method="post" action="${pageContext.request.contextPath}/clientes/guardar">
      <input type="hidden" name="id" id="clienteId" value="">
      <div class="form-group">
        <label>Nombre completo *</label>
        <input type="text" name="nombre" id="cNombre" class="form-control" placeholder="Ej: Carlos Ruiz" required>
      </div>
      <div class="form-row">
        <div class="form-group">
          <label>Teléfono</label>
          <input type="text" name="telefono" id="cTelefono" class="form-control" placeholder="Ej: 300 123 4567">
        </div>
        <div class="form-group">
          <label>Tipo</label>
          <select name="tipo" id="cTipo" class="form-control">
            <option value="nuevo">Nuevo</option>
            <option value="ocasional">Ocasional</option>
            <option value="frecuente">Frecuente</option>
          </select>
        </div>
      </div>
      <div class="form-group">
        <label>Correo electrónico</label>
        <input type="email" name="correo" id="cCorreo" class="form-control" placeholder="correo@ejemplo.com">
      </div>
      <div class="form-group">
        <label>Dirección</label>
        <input type="text" name="direccion" id="cDireccion" class="form-control" placeholder="Dirección (opcional)">
      </div>
      <div class="form-group">
        <label>Notas</label>
        <input type="text" name="notas" id="cNotas" class="form-control" placeholder="Notas adicionales">
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-secondary" onclick="closeModal('modalCliente')">Cancelar</button>
        <button type="submit" class="btn btn-primary"><i class="fa-solid fa-floppy-disk"></i> Guardar</button>
      </div>
    </form>
  </div>
</div>

<script>
function editarCliente(id,nombre,tel,correo,tipo,dir,notas){
  document.getElementById('modalClienteTitulo').textContent='Editar Cliente';
  document.getElementById('clienteId').value=id;
  document.getElementById('cNombre').value=nombre;
  document.getElementById('cTelefono').value=tel;
  document.getElementById('cCorreo').value=correo;
  document.getElementById('cTipo').value=tipo;
  document.getElementById('cDireccion').value=dir;
  document.getElementById('cNotas').value=notas;
  openModal('modalCliente');
}
document.getElementById('modalCliente').addEventListener('click',function(e){
  if(e.target===this) closeModal('modalCliente');
});
</script>

<jsp:include page="/WEB-INF/views/shared/footer.jsp"/>
