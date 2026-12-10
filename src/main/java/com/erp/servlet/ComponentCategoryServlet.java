package com.erp.servlet;

import com.erp.dao.ComponentCategoryDAO;
import com.erp.model.ComponentCategory;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/component-categories")
public class ComponentCategoryServlet extends HttpServlet {

    private ComponentCategoryDAO categoryDAO;

    @Override
    public void init() {
        categoryDAO = new ComponentCategoryDAO();
    }

    // Display all categories
    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        try {
            request.setAttribute(
                "categories",
                categoryDAO.getAllCategories()
            );

            request.getRequestDispatcher(
                "/component-categories.jsp"
            ).forward(request, response);

        } catch (SQLException e) {
            throw new ServletException(
                "Unable to retrieve categories", e
            );
        }
    }

    // Add, update and delete categories
    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        try {

            if ("add".equals(action)) {

                String name = request.getParameter("categoryName");

                if (name == null || name.trim().isEmpty()) {
                    throw new IllegalArgumentException(
                        "Category name cannot be empty."
                    );
                }

                ComponentCategory category = new ComponentCategory();
                category.setCategoryName(name.trim());

                categoryDAO.addCategory(category);

            } else if ("update".equals(action)) {

                int id = Integer.parseInt(
                    request.getParameter("categoryId")
                );

                String name = request.getParameter("categoryName");

                if (name == null || name.trim().isEmpty()) {
                    throw new IllegalArgumentException(
                        "Category name cannot be empty."
                    );
                }

                ComponentCategory category = new ComponentCategory();
                category.setCategoryId(id);
                category.setCategoryName(name.trim());

                categoryDAO.updateCategory(category);

            } else if ("delete".equals(action)) {

                int id = Integer.parseInt(
                    request.getParameter("categoryId")
                );

                categoryDAO.deleteCategory(id);

            } else {
                throw new IllegalArgumentException("Invalid action.");
            }

            response.sendRedirect(
                request.getContextPath() + "/component-categories"
            );

        } catch (IllegalArgumentException e) {

            request.setAttribute("error", e.getMessage());
            showCategories(request, response);

        } catch (SQLException e) {

            if ("23000".equals(e.getSQLState())) {
                request.setAttribute(
                    "error",
                    "Duplicate category name or category is already being used."
                );
            } else {
                throw new ServletException(
                    "Database operation failed", e
                );
            }

            showCategories(request, response);
        }
    }

    private void showCategories(HttpServletRequest request,
                                HttpServletResponse response)
            throws ServletException, IOException {

        try {
            request.setAttribute(
                "categories",
                categoryDAO.getAllCategories()
            );

            request.getRequestDispatcher(
                "/component-categories.jsp"
            ).forward(request, response);

        } catch (SQLException e) {
            throw new ServletException(
                "Unable to retrieve categories", e
            );
        }
    }
}