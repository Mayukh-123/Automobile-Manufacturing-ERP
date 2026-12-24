package com.erp.servlet;

import com.erp.dao.BOMDAO;
import com.erp.dao.ComponentDAO;
import com.erp.dao.VehicleModelDAO;
import com.erp.model.BOM;
import com.erp.model.BOMItem;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.sql.SQLException;
import java.time.LocalDate;
import java.time.format.DateTimeParseException;

@WebServlet("/bom")
public class BOMServlet extends HttpServlet {

    private final BOMDAO bomDAO = new BOMDAO();
    private final VehicleModelDAO modelDAO = new VehicleModelDAO();
    private final ComponentDAO componentDAO = new ComponentDAO();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        try {
            request.setAttribute("boms", bomDAO.getAllBOMs());
            request.setAttribute("models", modelDAO.getAllModels());
            request.setAttribute("components", componentDAO.getAllComponents());

            String selectedId = request.getParameter("bomId");

            if (selectedId != null && !selectedId.isBlank()) {
                int bomId = positiveId(selectedId);
                request.setAttribute("selectedBomId", bomId);
                request.setAttribute("items", bomDAO.getItemsByBOMId(bomId));
            }

            request.getRequestDispatcher("/bom.jsp")
                    .forward(request, response);

        } catch (IllegalArgumentException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid BOM ID.");
        } catch (SQLException e) {
            throw new ServletException("Could not load BOMs.", e);
        }
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        try {
            String action = request.getParameter("action");
            String redirect = request.getContextPath() + "/bom";

            if (action == null) {
                throw new IllegalArgumentException("Missing action.");
            }

            switch (action) {
                case "add": {
                    BOM bom = readBOM(request);
                    int bomId = bomDAO.addBOM(bom);
                    redirect += "?bomId=" + bomId;
                    break;
                }

                case "update": {
                    BOM bom = readBOM(request);
                    bom.setBomId(positiveId(request.getParameter("bomId")));
                    bomDAO.updateBOM(bom);
                    redirect += "?bomId=" + bom.getBomId();
                    break;
                }

                case "status": {
                    int bomId = positiveId(request.getParameter("bomId"));
                    bomDAO.updateBOMStatus(
                            bomId, request.getParameter("bomStatus"));
                    redirect += "?bomId=" + bomId;
                    break;
                }

                case "addItem": {
                    BOMItem item = readItem(request);
                    bomDAO.addBOMItem(item);
                    redirect += "?bomId=" + item.getBomId();
                    break;
                }

                case "updateItem": {
                    BOMItem item = readItem(request);
                    item.setBomItemId(
                            positiveId(request.getParameter("bomItemId")));
                    bomDAO.updateBOMItem(item);
                    redirect += "?bomId=" + item.getBomId();
                    break;
                }

                case "deleteItem": {
                    int bomId = positiveId(request.getParameter("bomId"));
                    int itemId = positiveId(request.getParameter("bomItemId"));
                    bomDAO.deleteBOMItem(bomId, itemId);
                    redirect += "?bomId=" + bomId;
                    break;
                }

                default:
                    throw new IllegalArgumentException("Invalid action.");
            }

            response.sendRedirect(redirect);

        } catch (IllegalArgumentException | DateTimeParseException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST,
                    "Invalid BOM data. Check the fields and try again.");
        } catch (SQLException e) {
            if (e.getErrorCode() == 1062) {
                response.sendError(HttpServletResponse.SC_CONFLICT,
                        "This BOM version or component already exists.");
            } else {
                throw new ServletException("Could not save BOM data.", e);
            }
        }
    }

    private BOM readBOM(HttpServletRequest request) {
        BOM bom = new BOM();
        bom.setModelId(positiveId(request.getParameter("modelId")));

        String version = request.getParameter("bomVersion");
        if (version == null || version.isBlank() || version.trim().length() > 20) {
            throw new IllegalArgumentException("Invalid BOM version.");
        }
        bom.setBomVersion(version.trim());

        LocalDate from = LocalDate.parse(request.getParameter("effectiveFrom"));
        bom.setEffectiveFrom(from);

        String end = request.getParameter("effectiveTo");
        if (end != null && !end.isBlank()) {
            LocalDate to = LocalDate.parse(end);
            if (to.isBefore(from)) {
                throw new IllegalArgumentException("Invalid end date.");
            }
            bom.setEffectiveTo(to);
        }

        return bom;
    }

    private BOMItem readItem(HttpServletRequest request) {
        BOMItem item = new BOMItem();
        item.setBomId(positiveId(request.getParameter("bomId")));
        item.setComponentId(positiveId(request.getParameter("componentId")));

        BigDecimal quantity = new BigDecimal(
                request.getParameter("quantityPerVehicle"));
        BigDecimal wastage = new BigDecimal(
                request.getParameter("wastagePercentage"));

        if (quantity.signum() <= 0 || quantity.scale() > 3
                || quantity.compareTo(new BigDecimal("999999999.999")) > 0
                || wastage.signum() < 0
                || wastage.compareTo(new BigDecimal("100")) > 0
                || wastage.scale() > 2) {
            throw new IllegalArgumentException("Invalid quantity or wastage.");
        }

        item.setQuantityPerVehicle(quantity);
        item.setWastagePercentage(wastage);
        return item;
    }

    private int positiveId(String value) {
        int id = Integer.parseInt(value);
        if (id <= 0) {
            throw new IllegalArgumentException("Invalid ID.");
        }
        return id;
    }
}