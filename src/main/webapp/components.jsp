<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List,com.erp.model.Component,com.erp.model.ComponentCategory" %>

<%!
    private String esc(Object value) {
        if (value == null) return "";
        return value.toString()
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    List<Component> components =
            (List<Component>) request.getAttribute("components");
    List<ComponentCategory> categories =
            (List<ComponentCategory>) request.getAttribute("categories");
    String base = request.getContextPath();
%>

<!DOCTYPE html>
<html>
<head>
    <title>Components | Automobile ERP</title>
    <link rel="stylesheet" href="<%= base %>/assets/css/style.css">
</head>
<body>
<div class="container">
    <h1>Components</h1>

    <h2>Add Component</h2>

    <% if (categories == null || categories.isEmpty()) { %>
        <p>Add a component category first.</p>
    <% } else { %>
        <form action="<%= base %>/components" method="post">
            <input type="hidden" name="action" value="add">

            <label>Component Code</label>
            <input type="text" name="componentCode" maxlength="30" required>

            <label>Component Name</label>
            <input type="text" name="componentName" maxlength="100" required>

            <label>Category</label>
            <select name="categoryId" required>
                <option value="">Select category</option>
                <% for (ComponentCategory cat : categories) { %>
                    <option value="<%= cat.getCategoryId() %>">
                        <%= esc(cat.getCategoryName()) %>
                    </option>
                <% } %>
            </select>

            <label>Unit of Measure</label>
            <input type="text" name="unitOfMeasure" maxlength="20" required>

            <label>Standard Cost</label>
            <input type="number" name="standardCost" min="0" step="0.01" required>

            <label>Reorder Level</label>
            <input type="number" name="reorderLevel" min="0" step="0.001" required>

            <label>Status</label>
            <select name="componentStatus">
                <option value="ACTIVE">ACTIVE</option>
                <option value="INACTIVE">INACTIVE</option>
                <option value="DISCONTINUED">DISCONTINUED</option>
            </select>

            <button type="submit">Add Component</button>
        </form>
    <% } %>

    <h2>Component List</h2>

    <% if (components == null || components.isEmpty()) { %>
        <p>No components found.</p>
    <% } else { %>
        <table>
            <thead>
                <tr>
                    <th>Code</th>
                    <th>Name</th>
                    <th>Category</th>
                    <th>Unit</th>
                    <th>Cost</th>
                    <th>Reorder Level</th>
                    <th>Status</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
            <% for (Component c : components) { %>
                <tr>
                    <td><%= esc(c.getComponentCode()) %></td>
                    <td><%= esc(c.getComponentName()) %></td>
                    <td>
                        <% for (ComponentCategory cat : categories) {
                            if (cat.getCategoryId() == c.getCategoryId()) {
                                out.print(esc(cat.getCategoryName()));
                                break;
                            }
                        } %>
                    </td>
                    <td><%= esc(c.getUnitOfMeasure()) %></td>
                    <td><%= esc(c.getStandardCost()) %></td>
                    <td><%= esc(c.getReorderLevel()) %></td>
                    <td><%= esc(c.getComponentStatus()) %></td>
                    <td>
                        <details>
                            <summary>Edit</summary>
                            <form action="<%= base %>/components" method="post">
                                <input type="hidden" name="action" value="update">
                                <input type="hidden" name="componentId"
                                       value="<%= c.getComponentId() %>">

                                <label>Code</label>
                                <input name="componentCode" maxlength="30"
                                       value="<%= esc(c.getComponentCode()) %>" required>

                                <label>Name</label>
                                <input name="componentName" maxlength="100"
                                       value="<%= esc(c.getComponentName()) %>" required>

                                <label>Category</label>
                                <select name="categoryId" required>
                                    <% for (ComponentCategory cat : categories) { %>
                                        <option value="<%= cat.getCategoryId() %>"
                                            <%= cat.getCategoryId() == c.getCategoryId()
                                                    ? "selected" : "" %>>
                                            <%= esc(cat.getCategoryName()) %>
                                        </option>
                                    <% } %>
                                </select>

                                <label>Unit</label>
                                <input name="unitOfMeasure" maxlength="20"
                                       value="<%= esc(c.getUnitOfMeasure()) %>" required>

                                <label>Standard Cost</label>
                                <input type="number" name="standardCost" min="0" step="0.01"
                                       value="<%= esc(c.getStandardCost()) %>" required>

                                <label>Reorder Level</label>
                                <input type="number" name="reorderLevel" min="0" step="0.001"
                                       value="<%= esc(c.getReorderLevel()) %>" required>

                                <input type="hidden" name="componentStatus"
                                       value="<%= esc(c.getComponentStatus()) %>">
                                <button type="submit">Save Changes</button>
                            </form>
                        </details>

                        <form action="<%= base %>/components" method="post">
                            <input type="hidden" name="action" value="status">
                            <input type="hidden" name="componentId"
                                   value="<%= c.getComponentId() %>">
                            <select name="componentStatus">
                                <% for (String status : new String[]{
                                        "ACTIVE", "INACTIVE", "DISCONTINUED"}) { %>
                                    <option value="<%= status %>"
                                        <%= status.equals(c.getComponentStatus())
                                                ? "selected" : "" %>>
                                        <%= status %>
                                    </option>
                                <% } %>
                            </select>
                            <button type="submit">Update Status</button>
                        </form>
                    </td>
                </tr>
            <% } %>
            </tbody>
        </table>
    <% } %>
</div>
</body>
</html>
