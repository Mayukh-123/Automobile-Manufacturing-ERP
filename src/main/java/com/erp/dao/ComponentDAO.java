package com.erp.dao;

import com.erp.model.Component;
import com.erp.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ComponentDAO {

    public List<Component> getAllComponents() throws SQLException {
        List<Component> components = new ArrayList<>();

        String sql = "SELECT c.* FROM components c "
                + "JOIN component_categories cat ON c.category_id = cat.category_id "
                + "ORDER BY c.component_id";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                Component component = new Component();
                component.setComponentId(rs.getInt("component_id"));
                component.setCategoryId(rs.getInt("category_id"));
                component.setComponentCode(rs.getString("component_code"));
                component.setComponentName(rs.getString("component_name"));
                component.setUnitOfMeasure(rs.getString("unit_of_measure"));
                component.setStandardCost(rs.getBigDecimal("standard_cost"));
                component.setReorderLevel(rs.getBigDecimal("reorder_level"));
                component.setComponentStatus(rs.getString("component_status"));
                components.add(component);
            }
        }
        return components;
    }

    public void addComponent(Component component) throws SQLException {
        String sql = "INSERT INTO components "
                + "(category_id, component_code, component_name, unit_of_measure, "
                + "standard_cost, reorder_level, component_status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, component.getCategoryId());
            ps.setString(2, component.getComponentCode());
            ps.setString(3, component.getComponentName());
            ps.setString(4, component.getUnitOfMeasure());
            ps.setBigDecimal(5, component.getStandardCost());
            ps.setBigDecimal(6, component.getReorderLevel());
            ps.setString(7, component.getComponentStatus());
            ps.executeUpdate();
        }
    }

    public void updateComponent(Component component) throws SQLException {
        String sql = "UPDATE components SET category_id = ?, component_code = ?, "
                + "component_name = ?, unit_of_measure = ?, standard_cost = ?, "
                + "reorder_level = ?, component_status = ? WHERE component_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, component.getCategoryId());
            ps.setString(2, component.getComponentCode());
            ps.setString(3, component.getComponentName());
            ps.setString(4, component.getUnitOfMeasure());
            ps.setBigDecimal(5, component.getStandardCost());
            ps.setBigDecimal(6, component.getReorderLevel());
            ps.setString(7, component.getComponentStatus());
            ps.setInt(8, component.getComponentId());
            ps.executeUpdate();
        }
    }

    public void updateComponentStatus(int componentId, String status)
            throws SQLException {
        String sql = "UPDATE components SET component_status = ? WHERE component_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setInt(2, componentId);
            ps.executeUpdate();
        }
    }
}