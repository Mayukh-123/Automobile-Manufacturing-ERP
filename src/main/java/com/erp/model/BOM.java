package com.erp.model;

import java.time.LocalDate;

public class BOM {
    private int bomId;
    private int modelId;
    private String bomVersion;
    private LocalDate effectiveFrom;
    private LocalDate effectiveTo;
    private String bomStatus;

    public BOM() {
    }

    public BOM(int bomId, int modelId, String bomVersion,
               LocalDate effectiveFrom, LocalDate effectiveTo,
               String bomStatus) {
        this.bomId = bomId;
        this.modelId = modelId;
        this.bomVersion = bomVersion;
        this.effectiveFrom = effectiveFrom;
        this.effectiveTo = effectiveTo;
        this.bomStatus = bomStatus;
    }

    public int getBomId() {
        return bomId;
    }

    public void setBomId(int bomId) {
        this.bomId = bomId;
    }

    public int getModelId() {
        return modelId;
    }

    public void setModelId(int modelId) {
        this.modelId = modelId;
    }

    public String getBomVersion() {
        return bomVersion;
    }

    public void setBomVersion(String bomVersion) {
        this.bomVersion = bomVersion;
    }

    public LocalDate getEffectiveFrom() {
        return effectiveFrom;
    }

    public void setEffectiveFrom(LocalDate effectiveFrom) {
        this.effectiveFrom = effectiveFrom;
    }

    public LocalDate getEffectiveTo() {
        return effectiveTo;
    }

    public void setEffectiveTo(LocalDate effectiveTo) {
        this.effectiveTo = effectiveTo;
    }

    public String getBomStatus() {
        return bomStatus;
    }

    public void setBomStatus(String bomStatus) {
        this.bomStatus = bomStatus;
    }
}