package com.erp.dao;

import com.erp.model.Supplier;
import com.erp.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class SupplierDAO {

    public List<Supplier> getAllSuppliers() throws SQLException {

        List<Supplier> suppliers = new ArrayList<>();

        String sql = "SELECT * FROM suppliers ORDER BY supplier_id";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                Supplier supplier = new Supplier();

                supplier.setSupplierId(rs.getInt("supplier_id"));
                supplier.setSupplierCode(rs.getString("supplier_code"));
                supplier.setSupplierName(rs.getString("supplier_name"));
                supplier.setContactPerson(rs.getString("contact_person"));
                supplier.setPhone(rs.getString("phone"));
                supplier.setEmail(rs.getString("email"));
                supplier.setAddress(rs.getString("address"));
                supplier.setSupplierStatus(rs.getString("supplier_status"));

                suppliers.add(supplier);
            }
        }

        return suppliers;
    }

    public boolean addSupplier(Supplier supplier) throws SQLException {

        String sql = "INSERT INTO suppliers "
                + "(supplier_code, supplier_name, contact_person, phone, "
                + "email, address, supplier_status) "
                + "VALUES (?, ?, ?, ?, ?, ?, ?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, supplier.getSupplierCode());
            ps.setString(2, supplier.getSupplierName());
            ps.setString(3, supplier.getContactPerson());
            ps.setString(4, supplier.getPhone());
            ps.setString(5, supplier.getEmail());
            ps.setString(6, supplier.getAddress());
            ps.setString(7, supplier.getSupplierStatus());

            return ps.executeUpdate() > 0;
        }
    }

    public boolean updateSupplier(Supplier supplier) throws SQLException {

        String sql = "UPDATE suppliers SET supplier_code=?, supplier_name=?, "
                + "contact_person=?, phone=?, email=?, address=?, "
                + "supplier_status=? WHERE supplier_id=?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, supplier.getSupplierCode());
            ps.setString(2, supplier.getSupplierName());
            ps.setString(3, supplier.getContactPerson());
            ps.setString(4, supplier.getPhone());
            ps.setString(5, supplier.getEmail());
            ps.setString(6, supplier.getAddress());
            ps.setString(7, supplier.getSupplierStatus());
            ps.setInt(8, supplier.getSupplierId());

            return ps.executeUpdate() > 0;
        }
    }

    public boolean updateSupplierStatus(int supplierId, String status)
            throws SQLException {

        String sql = "UPDATE suppliers SET supplier_status=? "
                + "WHERE supplier_id=?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, status);
            ps.setInt(2, supplierId);

            return ps.executeUpdate() > 0;
        }
    }
}
