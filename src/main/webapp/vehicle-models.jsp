<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List,com.erp.model.VehicleModel" %>
<%!
    private String escape(String value) {
        if (value == null) return "";
        return value.replace("&", "&amp;")
                    .replace("<", "&lt;")
                    .replace(">", "&gt;")
                    .replace("\"", "&quot;")
                    .replace("'", "&#39;");
    }
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Vehicle Models</title>
    <link rel="stylesheet"
          href="<%= request.getContextPath() %>/assets/css/style.css">
</head>
<body>
<div class="container">
    <h1>Vehicle Models</h1>

    <% if (request.getAttribute("error") != null) { %>
        <p class="error"><%= escape(request.getAttribute("error").toString()) %></p>
    <% } %>

    <h2>Add Vehicle Model</h2>
    <form method="post" action="<%= request.getContextPath() %>/vehicle-models">
        <input type="hidden" name="action" value="add">

        <label>Model Code</label>
        <input type="text" name="modelCode" maxlength="20" required>

        <label>Model Name</label>
        <input type="text" name="modelName" maxlength="100" required>

        <label>Vehicle Type</label>
        <select name="vehicleType" required>
            <option value="EV">EV</option>
            <option value="DIESEL">DIESEL</option>
        </select>

        <label>Base Price</label>
        <input type="number" name="basePrice" min="0" step="0.01" required>

        <input type="hidden" name="modelStatus" value="ACTIVE">
        <button type="submit">Add Model</button>
    </form>

    <h2>Vehicle Model List</h2>
    <table>
        <thead>
        <tr>
            <th>Code</th>
            <th>Name</th>
            <th>Type</th>
            <th>Base Price</th>
            <th>Status</th>
            <th>Actions</th>
        </tr>
        </thead>
        <tbody>
        <%
            List<VehicleModel> models =
                (List<VehicleModel>) request.getAttribute("models");
            if (models != null) {
                for (VehicleModel model : models) {
        %>
        <tr>
            <td><%= escape(model.getModelCode()) %></td>
            <td><%= escape(model.getModelName()) %></td>
            <td><%= escape(model.getVehicleType()) %></td>
            <td><%= model.getBasePrice() %></td>
            <td><%= escape(model.getModelStatus()) %></td>
            <td>
                <details>
                    <summary>Edit Model</summary>
                    <form method="post" action="<%= request.getContextPath() %>/vehicle-models">
                        <input type="hidden" name="action" value="update">
                        <input type="hidden" name="modelId" value="<%= model.getModelId() %>">

                        <label>Model Code</label>
                        <input name="modelCode" maxlength="20"
                               value="<%= escape(model.getModelCode()) %>" required>

                        <label>Model Name</label>
                        <input name="modelName" maxlength="100"
                               value="<%= escape(model.getModelName()) %>" required>

                        <label>Vehicle Type</label>
                        <select name="vehicleType">
                            <option value="EV" <%= "EV".equals(model.getVehicleType()) ? "selected" : "" %>>EV</option>
                            <option value="DIESEL" <%= "DIESEL".equals(model.getVehicleType()) ? "selected" : "" %>>DIESEL</option>
                        </select>

                        <label>Base Price</label>
                        <input type="number" name="basePrice" min="0" step="0.01"
                               value="<%= model.getBasePrice() %>" required>

                        <input type="hidden" name="modelStatus"
                               value="<%= escape(model.getModelStatus()) %>">
                        <button type="submit">Update Model</button>
                    </form>
                </details>

                <form method="post" action="<%= request.getContextPath() %>/vehicle-models">
                    <input type="hidden" name="action" value="status">
                    <input type="hidden" name="modelId" value="<%= model.getModelId() %>">
                    <select name="modelStatus">
                        <% for (String status : new String[]{"ACTIVE", "INACTIVE", "DISCONTINUED"}) { %>
                            <option value="<%= status %>"
                                <%= status.equals(model.getModelStatus()) ? "selected" : "" %>>
                                <%= status %>
                            </option>
                        <% } %>
                    </select>
                    <button type="submit">Change Status</button>
                </form>
            </td>
        </tr>
        <%      }
            }
        %>
        </tbody>
    </table>
</div>
</body>
</html>