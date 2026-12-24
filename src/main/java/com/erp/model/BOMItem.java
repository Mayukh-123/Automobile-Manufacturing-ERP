package com.erp.model;

import java.math.BigDecimal;

public class BOMItem {
    private int bomItemId;
    private int bomId;
    private int componentId;
    private BigDecimal quantityPerVehicle;
    private BigDecimal wastagePercentage;

    public BOMItem() {
    }

    public BOMItem(int bomItemId, int bomId, int componentId,
                   BigDecimal quantityPerVehicle,
                   BigDecimal wastagePercentage) {
        this.bomItemId = bomItemId;
        this.bomId = bomId;
        this.componentId = componentId;
        this.quantityPerVehicle = quantityPerVehicle;
        this.wastagePercentage = wastagePercentage;
    }

    public int getBomItemId() {
        return bomItemId;
    }

    public void setBomItemId(int bomItemId) {
        this.bomItemId = bomItemId;
    }

    public int getBomId() {
        return bomId;
    }

    public void setBomId(int bomId) {
        this.bomId = bomId;
    }

    public int getComponentId() {
        return componentId;
    }

    public void setComponentId(int componentId) {
        this.componentId = componentId;
    }

    public BigDecimal getQuantityPerVehicle() {
        return quantityPerVehicle;
    }

    public void setQuantityPerVehicle(BigDecimal quantityPerVehicle) {
        this.quantityPerVehicle = quantityPerVehicle;
    }

    public BigDecimal getWastagePercentage() {
        return wastagePercentage;
    }

    public void setWastagePercentage(BigDecimal wastagePercentage) {
        this.wastagePercentage = wastagePercentage;
    }
}