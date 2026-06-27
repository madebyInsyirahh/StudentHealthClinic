package com.controller;

import java.io.IOException;
import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import com.model.User;
import com.dao.UserDAO;

public class LoginServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private UserDAO userDAO = new UserDAO();

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String action = request.getParameter("action");

        try {
            if ("unifiedResetPassword".equals(action)) {
                handleUnifiedResetPassword(request, response);
            } else {
                handleLogin(request, response);
            }
        } catch (Exception e) {
            e.printStackTrace();
            request.setAttribute("errorMessage", "System processing error: " + e.getMessage());
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }

    private void handleLogin(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException, Exception {

        String userId = request.getParameter("userId");
        String pass = request.getParameter("password");
        String role = request.getParameter("role");

        User authenticatedUser = userDAO.validateUser(userId, pass, role);

        if (authenticatedUser != null) {
            HttpSession session = request.getSession();
            session.setAttribute("user", authenticatedUser);

            String userRole = authenticatedUser.getRole().toLowerCase();
            String targetPage;

            if ("student".equals(userRole)) {
                targetPage = "StudentController";
            } else if ("staff".equals(userRole)) {
                targetPage = "StaffController";
            } else if ("doctor".equals(userRole)) {
                targetPage = "DoctorController";
            } else {
                targetPage = "login.jsp";
            }
            response.sendRedirect(targetPage);
        } else {
            request.setAttribute("errorMessage", "Invalid ID, Password, or Role.");
            request.getRequestDispatcher("login.jsp").forward(request, response);
        }
    }

    // Unified 1-Interface verification and update method
    private void handleUnifiedResetPassword(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException, Exception {

        String userId = request.getParameter("userId");
        String role = request.getParameter("role");
        String newPassword = request.getParameter("newPassword");

        // 1. Check account existence
        boolean userExists = userDAO.checkUserExists(userId, role);

        if (!userExists) {
            request.setAttribute("errorMessage", "No account records found matching that ID and Role.");
            request.getRequestDispatcher("forgotPassword.jsp").forward(request, response);
            return;
        }

        // 2. Validate password parameters safety 
        if (newPassword == null || newPassword.trim().length() < 6) {
            request.setAttribute("errorMessage", "Password must be at least 6 characters long.");
            request.getRequestDispatcher("forgotPassword.jsp").forward(request, response);
            return;
        }

        // 3. Process direct change update
        userDAO.updatePassword(userId, role, newPassword.trim());

        // 4. Redirect DIRECTLY to login.jsp with a success flag parameter
        response.sendRedirect("login.jsp?success=true");
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.sendRedirect("login.jsp");
    }
}
