package com.erp.servlet;

import com.erp.dao.SupplierDAO;
import com.erp.model.Supplier;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/suppliers")
public class SupplierServlet extends HttpServlet {

    private SupplierDAO supplierDAO;

    @Override
    public void init() {
        supplierDAO = new SupplierDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        showSuppliers(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        try {

            if ("add".equals(action)) {

                Supplier supplier = getSupplierFromRequest(request);

                if (!isValidSupplier(supplier)) {
                    request.setAttribute("error", "Please enter valid supplier details.");
                    showSuppliers(request, response);
                    return;
                }

                supplierDAO.addSupplier(supplier);

            } else if ("update".equals(action)) {

                Supplier supplier = getSupplierFromRequest(request);

                supplier.setSupplierId(
                    Integer.parseInt(request.getParameter("supplierId"))
                );

                if (!isValidSupplier(supplier)) {
                    request.setAttribute("error", "Please enter valid supplier details.");
                    showSuppliers(request, response);
                    return;
                }

                supplierDAO.updateSupplier(supplier);

            } else if ("status".equals(action)) {

                int supplierId = Integer.parseInt(
                    request.getParameter("supplierId")
                );

                String status = request.getParameter("supplierStatus");

                if (!isValidStatus(status)) {
                    request.setAttribute("error", "Invalid supplier status.");
                    showSuppliers(request, response);
                    return;
                }

                supplierDAO.updateSupplierStatus(supplierId, status);

            } else {

                request.setAttribute("error", "Invalid action.");
                showSuppliers(request, response);
                return;
            }

            response.sendRedirect(
                request.getContextPath() + "/suppliers"
            );

        } catch (NumberFormatException e) {

            request.setAttribute("error", "Invalid supplier ID.");
            showSuppliers(request, response);

        } catch (SQLException e) {

            request.setAttribute(
                "error",
                "Database error: " + e.getMessage()
            );

            showSuppliers(request, response);
        }
    }

    private Supplier getSupplierFromRequest(HttpServletRequest request) {

        Supplier supplier = new Supplier();

        supplier.setSupplierCode(request.getParameter("supplierCode"));
        supplier.setSupplierName(request.getParameter("supplierName"));
        supplier.setContactPerson(request.getParameter("contactPerson"));
        supplier.setPhone(request.getParameter("phone"));
        supplier.setEmail(request.getParameter("email"));
        supplier.setAddress(request.getParameter("address"));

        String status = request.getParameter("supplierStatus");

        if (status == null || status.trim().isEmpty()) {
            status = "ACTIVE";
        }

        supplier.setSupplierStatus(status);

        return supplier;
    }

    private boolean isValidSupplier(Supplier supplier) {

        return supplier.getSupplierCode() != null
                && !supplier.getSupplierCode().trim().isEmpty()

                && supplier.getSupplierName() != null
                && !supplier.getSupplierName().trim().isEmpty()

                && isValidStatus(supplier.getSupplierStatus());
    }

    private boolean isValidStatus(String status) {

        return "ACTIVE".equals(status)
                || "INACTIVE".equals(status)
                || "BLACKLISTED".equals(status);
    }

    private void showSuppliers(HttpServletRequest request,
                               HttpServletResponse response)
            throws ServletException, IOException {

        try {

            request.setAttribute(
                "suppliers",
                supplierDAO.getAllSuppliers()
            );

            request.getRequestDispatcher("/suppliers.jsp")
                   .forward(request, response);

        } catch (SQLException e) {

            throw new ServletException(
                "Unable to retrieve suppliers.",
                e
            );
        }
    }
}