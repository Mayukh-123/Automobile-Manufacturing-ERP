package com.erp.model;

import java.math.BigDecimal;

public class VehicleModel {
    private int modelId;
    private String modelCode;
    private String modelName;
    private String vehicleType;
    private BigDecimal basePrice;
    private String modelStatus;

    public VehicleModel() {
    }

    public VehicleModel(int modelId, String modelCode, String modelName,
                        String vehicleType, BigDecimal basePrice,
                        String modelStatus) {
        this.modelId = modelId;
        this.modelCode = modelCode;
        this.modelName = modelName;
        this.vehicleType = vehicleType;
        this.basePrice = basePrice;
        this.modelStatus = modelStatus;
    }

    public int getModelId() {
        return modelId;
    }

    public void setModelId(int modelId) {
        this.modelId = modelId;
    }

    public String getModelCode() {
        return modelCode;
    }

    public void setModelCode(String modelCode) {
        this.modelCode = modelCode;
    }

    public String getModelName() {
        return modelName;
    }

    public void setModelName(String modelName) {
        this.modelName = modelName;
    }

    public String getVehicleType() {
        return vehicleType;
    }

    public void setVehicleType(String vehicleType) {
        this.vehicleType = vehicleType;
    }

    public BigDecimal getBasePrice() {
        return basePrice;
    }

    public void setBasePrice(BigDecimal basePrice) {
        this.basePrice = basePrice;
    }

    public String getModelStatus() {
        return modelStatus;
    }

    public void setModelStatus(String modelStatus) {
        this.modelStatus = modelStatus;
    }
}