<%@ page contentType="text/html;charset=UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<jsp:include page="/WEB-INF/views/shared/header.jsp">
  <jsp:param name="titulo" value="Usuarios"/>
  <jsp:param name="activePage" value="usuarios"/>
</jsp:include>

<c:if test="${not empty flash}">
  <div class="flash-msg flash-success"><i class="fa-solid fa-circle-check"></i> <c:out value="${flash}"/></div>
</c:if>

<div class="page-header">
  <div class="page-header-left">
    <h1><i class="fa-solid fa-user-gear" style="color:var(--orange);margin-right:10px;"></i>Gestión de Usuarios</h1>
    <p>Administra las cuentas del sistema · Grain Store</p>
  </div>
  <a href="${pageContext.request.contextPath}/registro" class="btn btn-primary">
    <i class="fa-solid fa-user-plus"></i> Nuevo Usuario
  </a>
</div>

<div class="panel">
  <div class="panel-header">
    <h3><i class="fa-solid fa-users"></i>Lista de Usuarios</h3>
    <span class="section-badge">${usuarios.size()} registros</span>
  </div>
  <div class="table-wrap" style="padding-top:16px;">
    <c:choose>
      <c:when test="${empty usuarios}">
        <div class="empty-state"><i class="fa-solid fa-users-slash"></i>No hay usuarios registrados.</div>
      </c:when>
      <c:otherwise>
        <table>
          <thead>
            <tr><th>#</th><th>Nombre</th><th>Cédula</th><th>Correo</th><th>Teléfono</th><th>Rol</th><th>Estado</th><th style="text-align:center;">Acción</th></tr>
          </thead>
          <tbody>
            <c:forEach var="u" items="${usuarios}" varStatus="s">
              <tr style="${u.activo ? '' : 'opacity:.45;'}">
                <td style="color:#bbb;font-size:11px;font-weight:700;">${s.count}</td>
                <td style="font-weight:700;"><c:out value="${u.nombreCompleto}"/></td>
                <td><c:out value="${u.cedula}"/></td>
                <td><c:out value="${u.correo}"/></td>
                <td><c:out value="${u.telefono}"/></td>
                <td>
                  <span class="badge" style="background:rgba(177,156,217,.2);color:#8b5cf6;">
                    <c:out value="${u.rol.nombre}"/>
                  </span>
                </td>
                <td>
                  <span class="badge" style="${u.activo ? 'background:rgba(39,174,96,.12);color:#27ae60;' : 'background:rgba(100,100,100,.12);color:#888;'}">
                    ${u.activo ? '✅ Activo' : '🚫 Inactivo'}
                  </span>
                </td>
                <td style="text-align:center;">
                  <form method="post" action="${pageContext.request.contextPath}/usuarios/toggle" style="display:inline;">
                    <input type="hidden" name="id" value="${u.id}">
                    <input type="hidden" name="activo" value="${u.activo ? 'false' : 'true'}">
                    <button type="submit" class="btn-icon" title="${u.activo ? 'Desactivar' : 'Activar'}"
                            style="background:rgba(${u.activo ? '231,76,60' : '39,174,96'},.12);color:${u.activo ? '#e74c3c' : '#27ae60'};">
                      <i class="fa-solid fa-${u.activo ? 'ban' : 'circle-check'}"></i>
                    </button>
                  </form>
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
