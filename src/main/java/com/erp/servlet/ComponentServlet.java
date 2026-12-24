package com.erp.servlet;

import com.erp.dao.ComponentCategoryDAO;
import com.erp.dao.ComponentDAO;
import com.erp.model.Component;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;

@WebServlet("/components")
public class ComponentServlet extends HttpServlet {

    private ComponentDAO componentDAO;
    private ComponentCategoryDAO categoryDAO;

    @Override
    public void init() {
        componentDAO = new ComponentDAO();
        categoryDAO = new ComponentCategoryDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {
        showComponents(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        try {
            if ("add".equals(action) || "update".equals(action)) {
                Component component = getComponentFromRequest(request);

                if (!isValidComponent(component)) {
                    request.setAttribute("error", "Please enter valid component details.");
                    showComponents(request, response);
                    return;
                }

                if ("add".equals(action)) {
                    componentDAO.addComponent(component);
                } else {
                    component.setComponentId(
                            Integer.parseInt(request.getParameter("componentId")));
                    componentDAO.updateComponent(component);
                }

            } else if ("status".equals(action)) {
                int componentId = Integer.parseInt(
                        request.getParameter("componentId"));
                String status = request.getParameter("componentStatus");

                if (componentId <= 0 || !isValidStatus(status)) {
                    request.setAttribute("error", "Invalid component ID or status.");
                    showComponents(request, response);
                    return;
                }

                componentDAO.updateComponentStatus(componentId, status);

            } else {
                request.setAttribute("error", "Invalid action.");
                showComponents(request, response);
                return;
            }

            response.sendRedirect(request.getContextPath() + "/components");

        } catch (IllegalArgumentException e) {
            request.setAttribute("error", "Invalid ID, cost, or reorder level.");
            showComponents(request, response);
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
            showComponents(request, response);
        }
    }

    private Component getComponentFromRequest(HttpServletRequest request) {
        Component component = new Component();

        component.setCategoryId(
                Integer.parseInt(request.getParameter("categoryId")));
        component.setComponentCode(request.getParameter("componentCode"));
        component.setComponentName(request.getParameter("componentName"));
        component.setUnitOfMeasure(request.getParameter("unitOfMeasure"));
        component.setStandardCost(
                new BigDecimal(request.getParameter("standardCost")));
        component.setReorderLevel(
                new BigDecimal(request.getParameter("reorderLevel")));

        String status = request.getParameter("componentStatus");
        if (status == null || status.trim().isEmpty()) {
            status = "ACTIVE";
        }
        component.setComponentStatus(status);

        return component;
    }

    private boolean isValidComponent(Component component) {
        return component.getCategoryId() > 0
                && component.getComponentCode() != null
                && !component.getComponentCode().trim().isEmpty()
                && component.getComponentName() != null
                && !component.getComponentName().trim().isEmpty()
                && component.getUnitOfMeasure() != null
                && !component.getUnitOfMeasure().trim().isEmpty()
                && component.getStandardCost().signum() >= 0
                && component.getReorderLevel().signum() >= 0
                && isValidStatus(component.getComponentStatus());
    }

    private boolean isValidStatus(String status) {
        return "ACTIVE".equals(status)
                || "INACTIVE".equals(status)
                || "DISCONTINUED".equals(status);
    }

    private void showComponents(HttpServletRequest request,
                                HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("components", componentDAO.getAllComponents());
            request.setAttribute("categories", categoryDAO.getAllCategories());
            request.getRequestDispatcher("/components.jsp")
                    .forward(request, response);
        } catch (SQLException e) {
            throw new ServletException("Unable to retrieve components.", e);
        }
    }
}