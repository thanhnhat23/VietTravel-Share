package model.bean;

public class Province {
    private int provinceId;
    private String provinceName;
    private String region;   // "Miền Bắc" | "Miền Trung" | "Miền Nam"
    private String note;

    public Province() {
    }

    public int getProvinceId() { return provinceId; }
    public void setProvinceId(int provinceId) { this.provinceId = provinceId; }

    public String getProvinceName() { return provinceName; }
    public void setProvinceName(String provinceName) { this.provinceName = provinceName; }

    public String getRegion() { return region; }
    public void setRegion(String region) { this.region = region; }

    public String getNote() { return note; }
    public void setNote(String note) { this.note = note; }
}
