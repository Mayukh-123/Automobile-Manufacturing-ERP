package com.erp.dao;

import com.erp.model.BOM;
import com.erp.model.BOMItem;
import com.erp.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BOMDAO {

    public List<BOM> getAllBOMs() throws SQLException {
        List<BOM> boms = new ArrayList<>();
        String sql = "SELECT * FROM bom ORDER BY bom_id DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                BOM bom = new BOM();
                bom.setBomId(rs.getInt("bom_id"));
                bom.setModelId(rs.getInt("model_id"));
                bom.setBomVersion(rs.getString("bom_version"));
                bom.setEffectiveFrom(
                        rs.getDate("effective_from").toLocalDate());

                Date endDate = rs.getDate("effective_to");
                bom.setEffectiveTo(
                        endDate == null ? null : endDate.toLocalDate());

                bom.setBomStatus(rs.getString("bom_status"));
                boms.add(bom);
            }
        }

        return boms;
    }

    public int addBOM(BOM bom) throws SQLException {
        String sql = "INSERT INTO bom "
                + "(model_id, bom_version, effective_from, effective_to, bom_status) "
                + "VALUES (?, ?, ?, ?, 'DRAFT')";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(
                     sql, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, bom.getModelId());
            ps.setString(2, bom.getBomVersion());
            ps.setDate(3, Date.valueOf(bom.getEffectiveFrom()));

            if (bom.getEffectiveTo() == null) {
                ps.setNull(4, Types.DATE);
            } else {
                ps.setDate(4, Date.valueOf(bom.getEffectiveTo()));
            }

            ps.executeUpdate();

            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) {
                    return keys.getInt(1);
                }
            }

            throw new SQLException("No BOM ID was returned.");
        }
    }

    public void updateBOM(BOM bom) throws SQLException {
        String sql = "UPDATE bom SET model_id = ?, bom_version = ?, "
                + "effective_from = ?, effective_to = ? WHERE bom_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, bom.getModelId());
            ps.setString(2, bom.getBomVersion());
            ps.setDate(3, Date.valueOf(bom.getEffectiveFrom()));

            if (bom.getEffectiveTo() == null) {
                ps.setNull(4, Types.DATE);
            } else {
                ps.setDate(4, Date.valueOf(bom.getEffectiveTo()));
            }

            ps.setInt(5, bom.getBomId());
            ps.executeUpdate();
        }
    }

    public void updateBOMStatus(int bomId, String status)
            throws SQLException {

        if (!"DRAFT".equals(status)
                && !"ACTIVE".equals(status)
                && !"RETIRED".equals(status)) {
            throw new IllegalArgumentException("Invalid BOM status.");
        }

        String sql = "UPDATE bom SET bom_status = ? WHERE bom_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setInt(2, bomId);
            ps.executeUpdate();
        }
    }

    public void addBOMItem(BOMItem item) throws SQLException {
        String sql = "INSERT INTO bom_items "
                + "(bom_id, component_id, quantity_per_vehicle, wastage_percentage) "
                + "VALUES (?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, item.getBomId());
            ps.setInt(2, item.getComponentId());
            ps.setBigDecimal(3, item.getQuantityPerVehicle());
            ps.setBigDecimal(4, item.getWastagePercentage());

            ps.executeUpdate();
        }
    }

    public List<BOMItem> getItemsByBOMId(int bomId) throws SQLException {
        List<BOMItem> items = new ArrayList<>();
        String sql = "SELECT * FROM bom_items WHERE bom_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, bomId);

            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    BOMItem item = new BOMItem();
                    item.setBomItemId(rs.getInt("bom_item_id"));
                    item.setBomId(rs.getInt("bom_id"));
                    item.setComponentId(rs.getInt("component_id"));
                    item.setQuantityPerVehicle(
                            rs.getBigDecimal("quantity_per_vehicle"));
                    item.setWastagePercentage(
                            rs.getBigDecimal("wastage_percentage"));
                    items.add(item);
                }
            }
        }

        return items;
    }

    public void updateBOMItem(BOMItem item) throws SQLException {
        String sql = "UPDATE bom_items SET component_id = ?, "
                + "quantity_per_vehicle = ?, wastage_percentage = ? "
                + "WHERE bom_item_id = ? AND bom_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, item.getComponentId());
            ps.setBigDecimal(2, item.getQuantityPerVehicle());
            ps.setBigDecimal(3, item.getWastagePercentage());
            ps.setInt(4, item.getBomItemId());
            ps.setInt(5, item.getBomId());

            ps.executeUpdate();
        }
    }

    public void deleteBOMItem(int bomId, int bomItemId) throws SQLException {
        String sql = "DELETE FROM bom_items "
                + "WHERE bom_id = ? AND bom_item_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, bomId);
            ps.setInt(2, bomItemId);
            ps.executeUpdate();
        }
    }
}