<%@ page import="java.util.List" %>
<%@ page import="com.erp.model.Supplier" %>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    List<Supplier> suppliers =
        (List<Supplier>) request.getAttribute("suppliers");

    String error = (String) request.getAttribute("error");
%>

<!DOCTYPE html>
<html>
<head>
    <title>Supplier Management</title>

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/assets/css/style.css">
</head>

<body>

<div class="container">

    <h1>Supplier Management</h1>

    <% if (error != null) { %>
        <p class="error"><%= error %></p>
    <% } %>

    <!-- ADD SUPPLIER -->

    <h2>Add Supplier</h2>

    <form action="${pageContext.request.contextPath}/suppliers"
          method="post">

        <input type="hidden" name="action" value="add">

        <label>Supplier Code:</label>
        <input type="text" name="supplierCode"
               maxlength="20" required>

        <label>Supplier Name:</label>
        <input type="text" name="supplierName"
               maxlength="120" required>

        <label>Contact Person:</label>
        <input type="text" name="contactPerson"
               maxlength="100">

        <label>Phone:</label>
        <input type="text" name="phone"
               maxlength="20">

        <label>Email:</label>
        <input type="email" name="email"
               maxlength="100">

        <label>Address:</label>
        <textarea name="address"
                  maxlength="255"></textarea>

        <input type="hidden"
               name="supplierStatus"
               value="ACTIVE">

        <button type="submit">Add Supplier</button>

    </form>

    <hr>

    <!-- SUPPLIER LIST -->

    <h2>Supplier List</h2>

    <table>

        <thead>
            <tr>
                <th>ID</th>
                <th>Code</th>
                <th>Name</th>
                <th>Contact Person</th>
                <th>Phone</th>
                <th>Email</th>
                <th>Address</th>
                <th>Status</th>
                <th>Update</th>
                <th>Change Status</th>
            </tr>
        </thead>

        <tbody>

        <% if (suppliers != null && !suppliers.isEmpty()) {

            for (Supplier s : suppliers) { %>

            <tr>

                <td><%= s.getSupplierId() %></td>

                <td><%= s.getSupplierCode() %></td>

                <td><%= s.getSupplierName() %></td>

                <td><%= s.getContactPerson() == null ? "" : s.getContactPerson() %></td>

                <td><%= s.getPhone() == null ? "" : s.getPhone() %></td>

                <td><%= s.getEmail() == null ? "" : s.getEmail() %></td>

                <td><%= s.getAddress() == null ? "" : s.getAddress() %></td>

                <td><%= s.getSupplierStatus() %></td>

                <!-- UPDATE SUPPLIER -->

                <td>

                    <form action="${pageContext.request.contextPath}/suppliers"
                          method="post">

                        <input type="hidden" name="action" value="update">

                        <input type="hidden"
                               name="supplierId"
                               value="<%= s.getSupplierId() %>">

                        <input type="text"
                               name="supplierCode"
                               value="<%= s.getSupplierCode() %>"
                               maxlength="20" required>

                        <input type="text"
                               name="supplierName"
                               value="<%= s.getSupplierName() %>"
                               maxlength="120" required>

                        <input type="text"
                               name="contactPerson"
                               value="<%= s.getContactPerson() == null ? "" : s.getContactPerson() %>"
                               maxlength="100">

                        <input type="text"
                               name="phone"
                               value="<%= s.getPhone() == null ? "" : s.getPhone() %>"
                               maxlength="20">

                        <input type="email"
                               name="email"
                               value="<%= s.getEmail() == null ? "" : s.getEmail() %>"
                               maxlength="100">

                        <input type="text"
                               name="address"
                               value="<%= s.getAddress() == null ? "" : s.getAddress() %>"
                               maxlength="255">

                        <input type="hidden"
                               name="supplierStatus"
                               value="<%= s.getSupplierStatus() %>">

                        <button type="submit">Update</button>

                    </form>

                </td>

                <!-- CHANGE STATUS -->

                <td>

                    <form action="${pageContext.request.contextPath}/suppliers"
                          method="post">

                        <input type="hidden" name="action" value="status">

                        <input type="hidden"
                               name="supplierId"
                               value="<%= s.getSupplierId() %>">

                        <select name="supplierStatus">

                            <option value="ACTIVE"
                                <%= "ACTIVE".equals(s.getSupplierStatus()) ? "selected" : "" %>>
                                Active
                            </option>

                            <option value="INACTIVE"
                                <%= "INACTIVE".equals(s.getSupplierStatus()) ? "selected" : "" %>>
                                Inactive
                            </option>

                            <option value="BLACKLISTED"
                                <%= "BLACKLISTED".equals(s.getSupplierStatus()) ? "selected" : "" %>>
                                Blacklisted
                            </option>

                        </select>

                        <button type="submit">Change</button>

                    </form>

                </td>

            </tr>

        <%  }

           } else { %>

            <tr>
                <td colspan="10">No suppliers found.</td>
            </tr>

        <% } %>

        </tbody>

    </table>

</div>

</body>
</html>