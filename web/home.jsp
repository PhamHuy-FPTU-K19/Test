<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Trang Home</title>
</head>
<body>

<table border="1" width="100%" style="background-color: #f8f9fa;">
    <tr>
        <td><h2>Xin chào, ${sessionScope.currentUser.fullName}!</h2></td>
        <td align="right">
            Vai trò của bạn: <b>${sessionScope.userRole}</b><br><br>
            <a href="${pageContext.request.contextPath}/home">Home</a> |
            <a href="${pageContext.request.contextPath}/report_lost?type=lost">Báo mất đồ</a> |
            <a href="${pageContext.request.contextPath}/report_lost?type=found">Báo nhặt đồ</a> |
            <a href="${pageContext.request.contextPath}/my_items">Các tin tôi đã đăng</a> |
            <a href="${pageContext.request.contextPath}/inbox" style="color: blue; font-weight: bold;">Hòm thư 📩</a> |
            <a href="${pageContext.request.contextPath}/logout">Đăng xuất</a>
        </td>
    </tr>
</table>

<c:if test="${not empty sessionScope.message}">
    <script>
        alert('${fn:escapeXml(sessionScope.message)}');
    </script>
    <c:remove var="message" scope="session"/>
</c:if>

<br>
<h3>Danh sách báo mất</h3>
<table border="1" width="100%" style="text-align: center;">
    <tr style="background-color: #f2f2f2;">
        <th>Họ và Tên người đăng (user_id)</th>
        <th>Hình ảnh</th>
        <th>Tiêu đề</th>
        <th>Vị trí</th>
        <th>Trạng thái</th> <th>Ngày báo mất</th>
        <th>Xem chi tiết</th>
    </tr>
    <c:forEach var="it" items="${lostItems}">
        <tr>
            <td><b>${it.ownerFullName} (${it.userId})</b></td>
            <td>
                <c:choose>
                    <c:when test="${not empty lostItemImages[it.itemId]}">
                        <img src="${pageContext.request.contextPath}/${lostItemImages[it.itemId]}" alt="img-${it.itemId}" style="max-width:140px; max-height:140px;">
                    </c:when>
                    <c:otherwise>Không có hình</c:otherwise>
                </c:choose>
            </td>
            <td>${it.title}</td>
            <td>${it.locationName}</td>
            <td><b>${it.status}</b></td> <td>${it.dateIncident}</td>
            <td><a href="${pageContext.request.contextPath}/item_detail?id=${it.itemId}">Xem chi tiết</a></td>
        </tr>
    </c:forEach>
    <c:if test="${empty lostItems}">
        <tr>
            <td colspan="7">Chưa có bài báo mất nào.</td>
        </tr>
    </c:if>
</table>

<br>
<h3>Danh sách báo nhặt</h3>
<table border="1" width="100%" style="text-align: center;">
    <tr style="background-color: #f2f2f2;">
        <th>Họ và Tên người đăng (user_id)</th>
        <th>Hình ảnh</th>
        <th>Tiêu đề</th>
        <th>Vị trí</th>
        <th>Trạng thái</th> <th>Ngày nhặt được</th>
        <th>Xem chi tiết</th>
    </tr>
    <c:forEach var="it" items="${foundItems}">
        <tr>
            <td><b>${it.ownerFullName} (${it.userId})</b></td>
            <td>
                <c:choose>
                    <c:when test="${not empty foundItemImages[it.itemId]}">
                        <img src="${pageContext.request.contextPath}/${foundItemImages[it.itemId]}" alt="img-${it.itemId}" style="max-width:140px; max-height:140px;">
                    </c:when>
                    <c:otherwise>Không có hình</c:otherwise>
                </c:choose>
            </td>
            <td>${it.title}</td>
            <td>${it.locationName}</td>
            <td><b>${it.status}</b></td> <td>${it.dateIncident}</td>
            <td><a href="${pageContext.request.contextPath}/item_detail?id=${it.itemId}">Xem chi tiết</a></td>
        </tr>
    </c:forEach>
    <c:if test="${empty foundItems}">
        <tr>
            <td colspan="7">Chưa có bài báo nhặt nào.</td>
        </tr>
    </c:if>
</table>

</body>
</html>