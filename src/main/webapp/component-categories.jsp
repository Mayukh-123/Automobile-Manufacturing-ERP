<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.List" %>
<%@ page import="com.erp.model.ComponentCategory" %>

<!DOCTYPE html>

<html> <head>     <title>Component Categories | Automobile ERP\</title>


<link rel="stylesheet"
      href="${pageContext.request.contextPath}/assets/css/style.css">


</head>

<body>

<div class="container">

<h1>Component Categories</h1>
<p>Manage component categories for automobile manufacturing.</p>

<% if (request.getAttribute("error") != null) { %>
    <div class="error">
        <%= request.getAttribute("error") %>
    </div>
<% } %>

<div class="form-section">

    <h2>Add New Category</h2>

    <form action="${pageContext.request.contextPath}/component-categories"
          method="post">

        <input type="hidden" name="action" value="add">

        <label>Category Name</label>

        <input type="text"
               name="categoryName"
               maxlength="80"
               placeholder="Enter category name"
               required>

        <button type="submit">Add Category</button>

    </form>

</div>

<div class="table-section">

    <h2>Existing Categories</h2>

    <table>

        <thead>
            <tr>
                <th>ID</th>
                <th>Category Name</th>
                <th>Actions</th>
            </tr>
        </thead>

        <tbody>

        <%
            List<ComponentCategory> categories =
                (List<ComponentCategory>) request.getAttribute("categories");

            if (categories != null && !categories.isEmpty()) {

                for (ComponentCategory category : categories) {
        %>

            <tr>

                <td><%= category.getCategoryId() %></td>

                <td>
                    <%= category.getCategoryName() %>
                </td>

                <td>

                    <form action="${pageContext.request.contextPath}/component-categories"
                          method="post"
                          class="inline-form">

                        <input type="hidden" name="action" value="update">

                        <input type="hidden"
                               name="categoryId"
                               value="<%= category.getCategoryId() %>">

                        <input type="text"
                               name="categoryName"
                               value="<%= category.getCategoryName() %>"
                               maxlength="80"
                               required>

                        <button type="submit">Update</button>

                    </form>

                    <form action="${pageContext.request.contextPath}/component-categories"
                          method="post"
                          class="inline-form"
                          onsubmit="return confirm('Delete this category?');">

                        <input type="hidden" name="action" value="delete">

                        <input type="hidden"
                               name="categoryId"
                               value="<%= category.getCategoryId() %>">

                        <button type="submit" class="delete-btn">
                            Delete
                        </button>

                    </form>

                </td>

            </tr>

        <%
                }

            } else {
        %>

            <tr>
                <td colspan="3">No categories found.</td>
            </tr>

        <%
            }
        %>

        </tbody>

    </table>

</div>


</div>

</body>
</html>
