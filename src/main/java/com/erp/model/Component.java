package com.erp.model;

import java.math.BigDecimal;

public class Component {
    private int componentId;
    private int categoryId;
    private String componentCode;
    private String componentName;
    private String unitOfMeasure;
    private BigDecimal standardCost;
    private BigDecimal reorderLevel;
    private String componentStatus;

    public Component() {
    }

    public Component(int componentId, int categoryId, String componentCode,
                     String componentName, String unitOfMeasure,
                     BigDecimal standardCost, BigDecimal reorderLevel,
                     String componentStatus) {
        this.componentId = componentId;
        this.categoryId = categoryId;
        this.componentCode = componentCode;
        this.componentName = componentName;
        this.unitOfMeasure = unitOfMeasure;
        this.standardCost = standardCost;
        this.reorderLevel = reorderLevel;
        this.componentStatus = componentStatus;
    }

    public int getComponentId() {
        return componentId;
    }

    public void setComponentId(int componentId) {
        this.componentId = componentId;
    }

    public int getCategoryId() {
        return categoryId;
    }

    public void setCategoryId(int categoryId) {
        this.categoryId = categoryId;
    }

    public String getComponentCode() {
        return componentCode;
    }

    public void setComponentCode(String componentCode) {
        this.componentCode = componentCode;
    }

    public String getComponentName() {
        return componentName;
    }

    public void setComponentName(String componentName) {
        this.componentName = componentName;
    }

    public String getUnitOfMeasure() {
        return unitOfMeasure;
    }

    public void setUnitOfMeasure(String unitOfMeasure) {
        this.unitOfMeasure = unitOfMeasure;
    }

    public BigDecimal getStandardCost() {
        return standardCost;
    }

    public void setStandardCost(BigDecimal standardCost) {
        this.standardCost = standardCost;
    }

    public BigDecimal getReorderLevel() {
        return reorderLevel;
    }

    public void setReorderLevel(BigDecimal reorderLevel) {
        this.reorderLevel = reorderLevel;
    }

    public String getComponentStatus() {
        return componentStatus;
    }

    public void setComponentStatus(String componentStatus) {
        this.componentStatus = componentStatus;
    }
}