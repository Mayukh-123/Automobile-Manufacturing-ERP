package com.erp.servlet;

import com.erp.dao.VehicleModelDAO;
import com.erp.model.VehicleModel;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;

@WebServlet("/vehicle-models")
public class VehicleModelServlet extends HttpServlet {

    private VehicleModelDAO modelDAO;

    @Override
    public void init() {
        modelDAO = new VehicleModelDAO();
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {
        showModels(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        try {
            if ("add".equals(action) || "update".equals(action)) {
                VehicleModel model = getModelFromRequest(request);

                if (!isValidModel(model)) {
                    request.setAttribute("error", "Please enter valid model details.");
                    showModels(request, response);
                    return;
                }

                if ("add".equals(action)) {
                    modelDAO.addModel(model);
                } else {
                    model.setModelId(Integer.parseInt(request.getParameter("modelId")));
                    modelDAO.updateModel(model);
                }

            } else if ("status".equals(action)) {
                int modelId = Integer.parseInt(request.getParameter("modelId"));
                String status = request.getParameter("modelStatus");

                if (!isValidStatus(status)) {
                    request.setAttribute("error", "Invalid model status.");
                    showModels(request, response);
                    return;
                }

                modelDAO.updateModelStatus(modelId, status);

            } else {
                request.setAttribute("error", "Invalid action.");
                showModels(request, response);
                return;
            }

            response.sendRedirect(request.getContextPath() + "/vehicle-models");

        } catch (NumberFormatException e) {
            request.setAttribute("error", "Invalid model ID or base price.");
            showModels(request, response);
        } catch (SQLException e) {
            request.setAttribute("error", "Database error: " + e.getMessage());
            showModels(request, response);
        }
    }

    private VehicleModel getModelFromRequest(HttpServletRequest request) {
        VehicleModel model = new VehicleModel();
        model.setModelCode(request.getParameter("modelCode"));
        model.setModelName(request.getParameter("modelName"));
        model.setVehicleType(request.getParameter("vehicleType"));
        model.setBasePrice(new BigDecimal(request.getParameter("basePrice")));

        String status = request.getParameter("modelStatus");
        if (status == null || status.trim().isEmpty()) {
            status = "ACTIVE";
        }
        model.setModelStatus(status);
        return model;
    }

    private boolean isValidModel(VehicleModel model) {
        return model.getModelCode() != null
                && !model.getModelCode().trim().isEmpty()
                && model.getModelName() != null
                && !model.getModelName().trim().isEmpty()
                && ("EV".equals(model.getVehicleType())
                    || "DIESEL".equals(model.getVehicleType()))
                && model.getBasePrice() != null
                && model.getBasePrice().signum() >= 0
                && isValidStatus(model.getModelStatus());
    }

    private boolean isValidStatus(String status) {
        return "ACTIVE".equals(status)
                || "INACTIVE".equals(status)
                || "DISCONTINUED".equals(status);
    }

    private void showModels(HttpServletRequest request,
                            HttpServletResponse response)
            throws ServletException, IOException {
        try {
            request.setAttribute("models", modelDAO.getAllModels());
            request.getRequestDispatcher("/vehicle-models.jsp")
                    .forward(request, response);
        } catch (SQLException e) {
            throw new ServletException("Unable to retrieve vehicle models.", e);
        }
    }
}