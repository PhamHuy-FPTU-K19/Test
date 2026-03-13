package controller;

import dal.ClaimDAO;
import dal.ItemDAO;
import dal.MessageDAO;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import model.Claims;
import model.Items;
import model.Message;
import model.Users;

public class itemDetailController extends HttpServlet {

    private boolean isBlank(String value) { return value == null || value.trim().isEmpty(); }

    private List<String> parseImagePaths(String imagesJson) {
        List<String> paths = new ArrayList<>();
        if (isBlank(imagesJson)) return paths;
        String raw = imagesJson.trim().replace("[", "").replace("]", "").replace("\"", "");
        if (isBlank(raw)) return paths;
        String[] tokens = raw.split(",");
        for (String token : tokens) {
            if (!isBlank(token)) paths.add(token.trim().replace("\\\\", "\\"));
        }
        return paths;
    }

    private void forwardDetail(int itemId, HttpServletRequest request, HttpServletResponse response, Users currentUser) throws ServletException, IOException {
        ItemDAO itemDAO = new ItemDAO();
        Items itemDetail = itemDAO.getItemById(itemId);
        if (itemDetail == null) {
            response.sendRedirect("my_items"); return;
        }

        MessageDAO messageDAO = new MessageDAO();
        List<Message> allMessages = messageDAO.getMessagesByItemId(itemId);
        List<Message> itemMessages = new ArrayList<>();
        boolean isItemOwner = currentUser.getUserId() == itemDetail.getUserId();
        boolean hasOtherMessages = false;

        // KIỂM TRA XEM ĐÃ CÓ AI NHẮN CHƯA
        for (Message msg : allMessages) {
            if (msg.getUserId() != itemDetail.getUserId()) {
                hasOtherMessages = true; // Đã có người ngoài nhắn tin
            }
            
            // Lọc tin nhắn để hiển thị: Người ngoài chỉ thấy tin của mình + tin của chủ bài
            if (isItemOwner || msg.getUserId() == currentUser.getUserId() || msg.getUserId() == itemDetail.getUserId()) {
                itemMessages.add(msg);
            }
        }

        ClaimDAO claimDAO = new ClaimDAO();
        List<Claims> claims = claimDAO.getClaimsByItemId(itemId);
        Map<Integer, Claims> claimByClaimer = new HashMap<>();
        for (Claims claim : claims) claimByClaimer.put(claim.getClaimerId(), claim);

        request.setAttribute("itemDetail", itemDetail);
        request.setAttribute("itemMessages", itemMessages);
        request.setAttribute("senderNames", messageDAO.getSenderNamesByItemId(itemId));
        request.setAttribute("imagePaths", parseImagePaths(itemDetail.getImagesJSON()));
        request.setAttribute("claimByClaimer", claimByClaimer);
        request.setAttribute("isItemOwner", isItemOwner);
        request.setAttribute("hasOtherMessages", hasOtherMessages); // Gửi cờ này ra JSP
        request.getRequestDispatcher("item_detail.jsp").forward(request, response);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) { response.sendRedirect("login"); return; }
        try {
            int itemId = Integer.parseInt(request.getParameter("id"));
            forwardDetail(itemId, request, response, (Users) session.getAttribute("currentUser"));
        } catch (Exception e) { response.sendRedirect("my_items"); }
    }

    private void handleSendMessage(HttpServletRequest request, HttpServletResponse response, Users currentUser) throws ServletException, IOException {
        int itemId = Integer.parseInt(request.getParameter("item_id"));
        Items itemDetail = new ItemDAO().getItemById(itemId);
        boolean isItemOwner = currentUser.getUserId() == itemDetail.getUserId();
        MessageDAO messageDAO = new MessageDAO();

        // 🚨 CHẶN BACKEND: CHỦ BÀI CỐ TÌNH GỬI KHI CHƯA CÓ AI NHẮN THÌ BÁO LỖI
        if (isItemOwner) {
            boolean hasOther = false;
            for (Message m : messageDAO.getMessagesByItemId(itemId)) {
                if (m.getUserId() != itemDetail.getUserId()) { hasOther = true; break; }
            }
            if (!hasOther) {
                request.setAttribute("ERROR", "Bạn không thể tự gửi tin nhắn cho bài viết của mình khi chưa có ai liên hệ.");
                forwardDetail(itemId, request, response, currentUser);
                return;
            }
        }

        String title = request.getParameter("title");
        String content = request.getParameter("message");
        
        if (messageDAO.insertMessage(currentUser.getUserId(), itemId, title, content)) { 
            // NẾU NGƯỜI A (KHÔNG PHẢI CHỦ BÀI) NHẮN -> TỰ ĐỘNG TẠO YÊU CẦU
            if (!isItemOwner && "found".equalsIgnoreCase(itemDetail.getType())) {
                ClaimDAO claimDAO = new ClaimDAO();
                if (claimDAO.getClaimByItemAndClaimer(itemId, currentUser.getUserId()) == null) {
                    claimDAO.insertClaim(itemId, currentUser.getUserId(), itemDetail.getUserId(), content);
                }
            }
            request.getSession().setAttribute("message", "Đã gửi tin nhắn thành công!");
            response.sendRedirect("item_detail?id=" + itemId);
        } else {
            request.setAttribute("ERROR", "Lỗi khi gửi tin nhắn.");
            forwardDetail(itemId, request, response, currentUser);
        }
    }

    private void handleRespondClaim(HttpServletRequest request, HttpServletResponse response, Users currentUser) throws ServletException, IOException {
        int itemId = Integer.parseInt(request.getParameter("item_id"));
        int claimId = Integer.parseInt(request.getParameter("claim_id"));
        String decision = request.getParameter("decision");

        ClaimDAO claimDAO = new ClaimDAO();
        Claims claim = claimDAO.getClaimById(claimId);

        if (claim != null && currentUser.getUserId() == claim.getRespondedBy() && "pending".equals(claim.getStatus())) {
            String newStatus = "accept".equals(decision) ? "approved" : "rejected";
            String msg = "accept".equals(decision) ? "Đã duyệt trả đồ" : "Đã từ chối";
            
            if (claimDAO.updateClaimStatus(claimId, newStatus, msg, currentUser.getUserId())) {
                new ItemDAO().updateItemStatus(itemId, "approved".equals(newStatus) ? "completed" : "processing");
                request.getSession().setAttribute("message", "Đã phản hồi yêu cầu!");
            }
        }
        response.sendRedirect("item_detail?id=" + itemId);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("currentUser") == null) { response.sendRedirect("login"); return; }
        
        Users currentUser = (Users) session.getAttribute("currentUser");
        if ("respond_claim".equals(request.getParameter("action"))) {
            handleRespondClaim(request, response, currentUser);
        } else {
            handleSendMessage(request, response, currentUser);
        }
    }
}