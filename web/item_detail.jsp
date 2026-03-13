<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Chi tiết bài đăng</title>
</head>
<body>
    <h2>Chi tiết bài đăng</h2>

    <c:if test="${not empty sessionScope.message}">
        <script>alert('${fn:escapeXml(sessionScope.message)}');</script>
        <c:remove var="message" scope="session"/>
    </c:if>

    <c:if test="${not empty ERROR}">
        <p style="color:red; font-weight:bold;">${ERROR}</p>
    </c:if>

    <a href="my_items">Quay lại Các tin tôi đã đăng</a>
    <br><br>

    <c:if test="${not empty itemDetail}">
        <table border="1" width="100%">
            <tr><td width="20%">Người đăng</td><td>${itemDetail.ownerFullName}</td></tr>
            <tr><td>Tiêu đề</td><td>${itemDetail.title}</td></tr>
            <tr><td>Mô tả</td><td>${itemDetail.description}</td></tr>
            <tr><td>Trạng thái</td><td><b>${itemDetail.status}</b></td></tr>
            <tr>
                <td>Hình ảnh</td>
                <td>
                    <c:choose>
                        <c:when test="${not empty imagePaths}">
                            <c:forEach var="imgPath" items="${imagePaths}">
                                <img src="${pageContext.request.contextPath}/${imgPath}" style="max-width:200px; margin:5px; border:1px solid #ccc;">
                            </c:forEach>
                        </c:when>
                        <c:otherwise>Không có hình</c:otherwise>
                    </c:choose>
                </td>
            </tr>
        </table>

        <br>
        <h3>💬 Tin nhắn & Yêu cầu</h3>
        <table border="1" width="100%" style="text-align: center;">
            <tr style="background-color: #f2f2f2;">
                <th>Người gửi</th>
                <th>Tiêu đề</th>
                <th>Nội dung</th>
                <th>Thời gian</th>
                <th>Trạng thái Yêu cầu</th>
                <th>Hành động (Chủ bài)</th>
            </tr>
            <c:forEach var="m" items="${itemMessages}">
                <c:set var="msgClaim" value="${claimByClaimer[m.userId]}"/>
                <tr>
                    <td>
                        <b>${senderNames[m.userId]}</b>
                        <c:if test="${m.userId == itemDetail.userId}"><br><small style="color: blue;">(Chủ bài)</small></c:if>
                    </td>
                    <td>${m.title}</td>
                    <td>${m.message}</td>
                    <td>${m.createdAt}</td>
                    <td>
                        <c:choose>
                            <c:when test="${not empty msgClaim and m.userId != itemDetail.userId}">
                                <c:choose>
                                    <c:when test="${msgClaim.status eq 'pending'}"><b style="color: orange;">Chưa xác nhận</b></c:when>
                                    <c:when test="${msgClaim.status eq 'approved'}"><b style="color: green;">Đã chấp nhận</b></c:when>
                                    <c:when test="${msgClaim.status eq 'rejected'}"><b style="color: red;">Đã bác bỏ</b></c:when>
                                </c:choose>
                            </c:when>
                            <c:otherwise>-</c:otherwise>
                        </c:choose>
                    </td>
                    <td>
                        <c:choose>
                            <c:when test="${isItemOwner and m.userId != itemDetail.userId}">
                                <c:choose>
                                    <c:when test="${not empty msgClaim and msgClaim.status eq 'pending'}">
                                        <form action="item_detail" method="post" style="margin:0;">
                                            <input type="hidden" name="action" value="respond_claim">
                                            <input type="hidden" name="item_id" value="${itemDetail.itemId}">
                                            <input type="hidden" name="claim_id" value="${msgClaim.claimId}">
                                            <button type="submit" name="decision" value="accept" style="color: white; background-color: green; padding: 5px;">Approve</button>
                                            <button type="submit" name="decision" value="reject" style="color: white; background-color: red; padding: 5px;">Reject</button>
                                        </form>
                                    </c:when>
                                    <c:when test="${not empty msgClaim}"><b>Đã xử lý</b></c:when>
                                </c:choose>
                            </c:when>
                            <c:otherwise>-</c:otherwise>
                        </c:choose>
                    </td>
                </tr>
            </c:forEach>
            <c:if test="${empty itemMessages}"><tr><td colspan="6">Chưa có ai nhắn tin.</td></tr></c:if>
        </table>

        <br>
        <h3>✍ Gửi Tin Nhắn</h3>
        
        <c:choose>
            <c:when test="${!isItemOwner}">
                <form action="item_detail" method="post">
                    <input type="hidden" name="action" value="send_message">
                    <input type="hidden" name="item_id" value="${itemDetail.itemId}">
                    <table border="0">
                        <tr><td>Tiêu đề (*)</td><td><input type="text" name="title" required size="40"></td></tr>
                        <tr><td>Nội dung (*)</td><td><textarea name="message" rows="4" cols="42" required></textarea></td></tr>
                        <tr>
                            <td></td>
                            <td>
                                <button type="submit" style="padding: 5px 15px;">Gửi tin nhắn</button>
                                <c:if test="${itemDetail.type eq 'found'}">
                                    <br><small style="color: gray;">* Gửi tin nhắn đồng nghĩa với việc tự tạo Yêu cầu nhận lại đồ.</small>
                                </c:if>
                            </td>
                        </tr>
                    </table>
                </form>
            </c:when>
            
            <c:when test="${isItemOwner and hasOtherMessages}">
                <form action="item_detail" method="post">
                    <input type="hidden" name="action" value="send_message">
                    <input type="hidden" name="item_id" value="${itemDetail.itemId}">
                    <table border="0">
                        <tr><td>Tiêu đề (*)</td><td><input type="text" name="title" value="Phản hồi từ Chủ bài" required size="40"></td></tr>
                        <tr><td>Nội dung (*)</td><td><textarea name="message" rows="4" cols="42" placeholder="Nhập câu trả lời của bạn..." required></textarea></td></tr>
                        <tr>
                            <td></td>
                            <td><button type="submit" style="padding: 5px 15px; background-color: #007bff; color: white; border: none; cursor: pointer;">Gửi phản hồi</button></td>
                        </tr>
                    </table>
                </form>
            </c:when>
            
            <c:otherwise>
                <p style="color: #dc3545; font-weight: bold; font-size: 16px;">
                    ❌ Bạn là chủ bài đăng, không thể tự gửi tin nhắn cho chính bài viết của mình khi chưa có ai liên hệ.
                </p>
            </c:otherwise>
        </c:choose>
        
    </c:if>
</body>
</html>