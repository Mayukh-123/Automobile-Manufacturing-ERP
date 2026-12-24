package com.erp.dao;

import com.erp.model.VehicleModel;
import com.erp.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class VehicleModelDAO {

    public List<VehicleModel> getAllModels() throws SQLException {
        List<VehicleModel> models = new ArrayList<>();
        String sql = "SELECT * FROM vehicle_models ORDER BY model_id";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {
                VehicleModel model = new VehicleModel();
                model.setModelId(rs.getInt("model_id"));
                model.setModelCode(rs.getString("model_code"));
                model.setModelName(rs.getString("model_name"));
                model.setVehicleType(rs.getString("vehicle_type"));
                model.setBasePrice(rs.getBigDecimal("base_price"));
                model.setModelStatus(rs.getString("model_status"));
                models.add(model);
            }
        }
        return models;
    }

    public void addModel(VehicleModel model) throws SQLException {
        String sql = "INSERT INTO vehicle_models "
                + "(model_code, model_name, vehicle_type, base_price, model_status) "
                + "VALUES (?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, model.getModelCode());
            ps.setString(2, model.getModelName());
            ps.setString(3, model.getVehicleType());
            ps.setBigDecimal(4, model.getBasePrice());
            ps.setString(5, model.getModelStatus());
            ps.executeUpdate();
        }
    }

    public void updateModel(VehicleModel model) throws SQLException {
        String sql = "UPDATE vehicle_models SET model_code = ?, model_name = ?, "
                + "vehicle_type = ?, base_price = ?, model_status = ? "
                + "WHERE model_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, model.getModelCode());
            ps.setString(2, model.getModelName());
            ps.setString(3, model.getVehicleType());
            ps.setBigDecimal(4, model.getBasePrice());
            ps.setString(5, model.getModelStatus());
            ps.setInt(6, model.getModelId());
            ps.executeUpdate();
        }
    }

    public void updateModelStatus(int modelId, String status) throws SQLException {
        String sql = "UPDATE vehicle_models SET model_status = ? WHERE model_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setInt(2, modelId);
            ps.executeUpdate();
        }
    }
}