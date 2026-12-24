<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="java.util.List,com.erp.model.BOM,com.erp.model.BOMItem,com.erp.model.VehicleModel,com.erp.model.Component" %>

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
    List<BOM> boms = (List<BOM>) request.getAttribute("boms");
    List<VehicleModel> models =
            (List<VehicleModel>) request.getAttribute("models");
    List<Component> components =
            (List<Component>) request.getAttribute("components");
    List<BOMItem> items = (List<BOMItem>) request.getAttribute("items");
    Integer selectedId = (Integer) request.getAttribute("selectedBomId");
    String base = request.getContextPath();

    BOM selected = null;
    for (BOM b : boms) {
        if (selectedId != null && b.getBomId() == selectedId.intValue()) {
            selected = b;
            break;
        }
    }
%>

<!DOCTYPE html>
<html>
<head>
    <title>Bill of Materials | Automobile ERP</title>
    <link rel="stylesheet" href="<%= base %>/assets/css/style.css">
</head>
<body>
<div class="container">
    <h1>Bill of Materials (BOM)</h1>

    <h2>Create Draft BOM</h2>

    <% if (models.isEmpty()) { %>
        <p>Add a vehicle model first.</p>
    <% } else { %>
        <form action="<%= base %>/bom" method="post">
            <input type="hidden" name="action" value="add">

            <label>Vehicle Model</label>
            <select name="modelId" required>
                <option value="">Select model</option>
                <% for (VehicleModel m : models) { %>
                    <option value="<%= m.getModelId() %>">
                        <%= esc(m.getModelCode()) %> - <%= esc(m.getModelName()) %>
                    </option>
                <% } %>
            </select>

            <label>BOM Version</label>
            <input name="bomVersion" maxlength="20" placeholder="V1" required>

            <label>Effective From</label>
            <input type="date" name="effectiveFrom" required>

            <label>Effective To (optional)</label>
            <input type="date" name="effectiveTo">

            <button type="submit">Create Draft</button>
        </form>
    <% } %>

    <h2>BOM List</h2>

    <% if (boms.isEmpty()) { %>
        <p>No BOMs found.</p>
    <% } else { %>
        <table>
            <thead>
                <tr>
                    <th>Model</th>
                    <th>Version</th>
                    <th>From</th>
                    <th>To</th>
                    <th>Status</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
            <% for (BOM b : boms) {
                String modelName = "Model #" + b.getModelId();
                for (VehicleModel m : models) {
                    if (m.getModelId() == b.getModelId()) {
                        modelName = m.getModelName();
                        break;
                    }
                }
            %>
                <tr>
                    <td><%= esc(modelName) %></td>
                    <td><%= esc(b.getBomVersion()) %></td>
                    <td><%= esc(b.getEffectiveFrom()) %></td>
                    <td><%= esc(b.getEffectiveTo()) %></td>
                    <td><%= esc(b.getBomStatus()) %></td>
                    <td>
                        <a href="<%= base %>/bom?bomId=<%= b.getBomId() %>">
                            Manage Items
                        </a>

                        <details>
                            <summary>Edit BOM</summary>
                            <form action="<%= base %>/bom" method="post">
                                <input type="hidden" name="action" value="update">
                                <input type="hidden" name="bomId" value="<%= b.getBomId() %>">

                                <label>Vehicle Model</label>
                                <select name="modelId" required>
                                    <% for (VehicleModel m : models) { %>
                                        <option value="<%= m.getModelId() %>"
                                            <%= m.getModelId() == b.getModelId() ? "selected" : "" %>>
                                            <%= esc(m.getModelName()) %>
                                        </option>
                                    <% } %>
                                </select>

                                <label>BOM Version</label>
                                <input name="bomVersion" maxlength="20"
                                       value="<%= esc(b.getBomVersion()) %>" required>

                                <label>Effective From</label>
                                <input type="date" name="effectiveFrom"
                                       value="<%= esc(b.getEffectiveFrom()) %>" required>

                                <label>Effective To</label>
                                <input type="date" name="effectiveTo"
                                       value="<%= esc(b.getEffectiveTo()) %>">

                                <button type="submit">Save Changes</button>
                            </form>
                        </details>

                        <form action="<%= base %>/bom" method="post">
                            <input type="hidden" name="action" value="status">
                            <input type="hidden" name="bomId" value="<%= b.getBomId() %>">
                            <select name="bomStatus">
                                <% for (String status : new String[]{"DRAFT", "ACTIVE", "RETIRED"}) { %>
                                    <option value="<%= status %>"
                                        <%= status.equals(b.getBomStatus()) ? "selected" : "" %>>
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

    <% if (selected != null) { %>
        <h2>Items for BOM <%= esc(selected.getBomVersion()) %></h2>

        <% if (components.isEmpty()) { %>
            <p>Add a component first.</p>
        <% } else { %>
            <form action="<%= base %>/bom" method="post">
                <input type="hidden" name="action" value="addItem">
                <input type="hidden" name="bomId" value="<%= selected.getBomId() %>">

                <label>Component</label>
                <select name="componentId" required>
                    <option value="">Select component</option>
                    <% for (Component c : components) { %>
                        <option value="<%= c.getComponentId() %>">
                            <%= esc(c.getComponentCode()) %> - <%= esc(c.getComponentName()) %>
                        </option>
                    <% } %>
                </select>

                <label>Quantity Per Vehicle</label>
                <input type="number" name="quantityPerVehicle"
                       min="0.001" max="999999999.999" step="0.001" required>

                <label>Wastage Percentage</label>
                <input type="number" name="wastagePercentage"
                       min="0" max="100" step="0.01" value="0" required>

                <button type="submit">Add Item</button>
            </form>
        <% } %>

        <% if (items == null || items.isEmpty()) { %>
            <p>No items added to this BOM yet.</p>
        <% } else { %>
            <table>
                <thead>
                    <tr>
                        <th>Component</th>
                        <th>Quantity</th>
                        <th>Wastage %</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                <% for (BOMItem item : items) {
                    String componentName = "Component #" + item.getComponentId();
                    for (Component c : components) {
                        if (c.getComponentId() == item.getComponentId()) {
                            componentName = c.getComponentName();
                            break;
                        }
                    }
                %>
                    <tr>
                        <td><%= esc(componentName) %></td>
                        <td><%= esc(item.getQuantityPerVehicle()) %></td>
                        <td><%= esc(item.getWastagePercentage()) %></td>
                        <td>
                            <details>
                                <summary>Edit Item</summary>
                                <form action="<%= base %>/bom" method="post">
                                    <input type="hidden" name="action" value="updateItem">
                                    <input type="hidden" name="bomId" value="<%= selected.getBomId() %>">
                                    <input type="hidden" name="bomItemId" value="<%= item.getBomItemId() %>">

                                    <label>Component</label>
                                    <select name="componentId" required>
                                        <% for (Component c : components) { %>
                                            <option value="<%= c.getComponentId() %>"
                                                <%= c.getComponentId() == item.getComponentId()
                                                        ? "selected" : "" %>>
                                                <%= esc(c.getComponentName()) %>
                                            </option>
                                        <% } %>
                                    </select>

                                    <label>Quantity Per Vehicle</label>
                                    <input type="number" name="quantityPerVehicle"
                                           min="0.001" max="999999999.999" step="0.001"
                                           value="<%= esc(item.getQuantityPerVehicle()) %>" required>

                                    <label>Wastage Percentage</label>
                                    <input type="number" name="wastagePercentage"
                                           min="0" max="100" step="0.01"
                                           value="<%= esc(item.getWastagePercentage()) %>" required>

                                    <button type="submit">Save Item</button>
                                </form>
                            </details>

                            <form action="<%= base %>/bom" method="post"
                                  onsubmit="return confirm('Remove this item from the BOM?');">
                                <input type="hidden" name="action" value="deleteItem">
                                <input type="hidden" name="bomId" value="<%= selected.getBomId() %>">
                                <input type="hidden" name="bomItemId" value="<%= item.getBomItemId() %>">
                                <button type="submit">Remove Item</button>
                            </form>
                        </td>
                    </tr>
                <% } %>
                </tbody>
            </table>
        <% } %>
    <% } else if (selectedId != null) { %>
        <p>BOM not found.</p>
    <% } %>
</div>
</body>
</html>