package com.erp.dao;

import com.erp.model.ComponentCategory;
import com.erp.util.DBConnection;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ComponentCategoryDAO {

    // 1. Display all categories
    public List<ComponentCategory> getAllCategories()
            throws SQLException {

        List<ComponentCategory> categories = new ArrayList<>();

        String sql = "SELECT * FROM component_categories ORDER BY category_id";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {

            while (rs.next()) {

                ComponentCategory category = new ComponentCategory();

                category.setCategoryId(rs.getInt("category_id"));
                category.setCategoryName(rs.getString("category_name"));

                categories.add(category);
            }
        }

        return categories;
    }

    // 2. Add a new category
    public boolean addCategory(ComponentCategory category)
            throws SQLException {

        String sql = "INSERT INTO component_categories (category_name) VALUES (?)";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, category.getCategoryName());

            return ps.executeUpdate() > 0;
        }
    }

    // 3. Update an existing category
    public boolean updateCategory(ComponentCategory category)
            throws SQLException {

        String sql = "UPDATE component_categories SET category_name = ? WHERE category_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setString(1, category.getCategoryName());
            ps.setInt(2, category.getCategoryId());

            return ps.executeUpdate() > 0;
        }
    }

    // 4. Delete a category
    public boolean deleteCategory(int categoryId)
            throws SQLException {

        String sql = "DELETE FROM component_categories WHERE category_id = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {

            ps.setInt(1, categoryId);

            return ps.executeUpdate() > 0;
        }
    }
}