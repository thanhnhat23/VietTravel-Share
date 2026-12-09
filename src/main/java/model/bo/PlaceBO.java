package model.bo;

import model.bean.Place;
import model.bean.User;
import model.dao.PlaceDAO;
import model.utils.ValidationUtil;

import java.sql.SQLException;
import java.util.List;

public class PlaceBO {

    private final PlaceDAO placeDAO = new PlaceDAO();

    public List<Place> searchApprovedPlaces(String keyword, int provinceId, int categoryId, String region)
            throws SQLException {
        return placeDAO.searchApprovedPlaces(keyword, provinceId, categoryId, region);
    }

    public List<Place> getPlacesByUser(int userId) throws SQLException {
        if (userId <= 0) {
            return List.of();
        }
        return placeDAO.getPlacesByUser(userId);
    }

    public List<Place> getAllPlacesForAdmin(String keyword, String status) throws SQLException {
        return placeDAO.getAllPlacesForAdmin(keyword, normalizeStatus(status, ""));
    }

    public Place getPlaceById(int placeId) throws SQLException {
        if (placeId <= 0) {
            return null;
        }
        return placeDAO.getPlaceById(placeId);
    }

    public void incrementViews(int placeId) throws SQLException {
        if (placeId > 0) {
            placeDAO.incrementViews(placeId);
        }
    }

    public boolean canModifyPlace(User user, Place place) {
        if (user == null || place == null) {
            return false;
        }
        return user.isAdmin() || user.getUserId() == place.getUserId();
    }

    public String getDefaultImageByCategory(int categoryId) {
        switch (categoryId) {
            case 1: return "assets/images/beach.jpg";
            case 2: return "assets/images/mountain.jpg";
            case 3: return "assets/images/heritage.jpg";
            case 4: return "assets/images/food.jpg";
            case 5: return "assets/images/eco.jpg";
            case 6: return "assets/images/resort.jpg";
            default: return "assets/images/default.jpg";
        }
    }

    /**
     * Validate và thêm địa điểm mới. Trả về null nếu thành công, ngược lại trả về thông báo lỗi.
     */
    public String addPlace(Place place, User currentUser) throws SQLException {
        if (currentUser == null) {
            return "Vui lòng đăng nhập để đăng địa điểm.";
        }
        String validationError = validatePlaceFields(place);
        if (validationError != null) {
            return validationError;
        }

        place.setTitle(ValidationUtil.safeTrim(place.getTitle()));
        place.setDescription(ValidationUtil.safeTrim(place.getDescription()));
        place.setAddress(ValidationUtil.safeTrim(place.getAddress()));
        place.setUserId(currentUser.getUserId());

        if (ValidationUtil.isBlank(place.getImageUrl())) {
            place.setImageUrl(getDefaultImageByCategory(place.getCategoryId()));
        } else {
            place.setImageUrl(ValidationUtil.safeTrim(place.getImageUrl()));
        }

        // Quy tắc SPEC: Admin thêm -> mặc định approved (hoặc chọn trạng thái hợp lệ); User -> luôn pending
        if (currentUser.isAdmin()) {
            place.setStatus(normalizeStatus(place.getStatus(), "approved"));
        } else {
            place.setStatus("pending");
        }

        boolean ok = placeDAO.addPlace(place);
        return ok ? null : "Không thể lưu địa điểm. Vui lòng thử lại.";
    }

    /**
     * Validate và cập nhật địa điểm. Trả về null nếu thành công, ngược lại trả về thông báo lỗi.
     */
    public String updatePlace(Place place, Place existing, User currentUser) throws SQLException {
        if (!canModifyPlace(currentUser, existing)) {
            return "Bạn không có quyền chỉnh sửa địa điểm này.";
        }
        String validationError = validatePlaceFields(place);
        if (validationError != null) {
            return validationError;
        }

        place.setPlaceId(existing.getPlaceId());
        place.setTitle(ValidationUtil.safeTrim(place.getTitle()));
        place.setDescription(ValidationUtil.safeTrim(place.getDescription()));
        place.setAddress(ValidationUtil.safeTrim(place.getAddress()));

        if (ValidationUtil.isBlank(place.getImageUrl())) {
            place.setImageUrl(!ValidationUtil.isBlank(existing.getImageUrl())
                    ? existing.getImageUrl()
                    : getDefaultImageByCategory(place.getCategoryId()));
        } else {
            place.setImageUrl(ValidationUtil.safeTrim(place.getImageUrl()));
        }

        // Quy tắc SPEC: User sửa bài -> về pending chờ duyệt lại; Admin có thể chọn trạng thái
        if (currentUser.isAdmin()) {
            place.setStatus(normalizeStatus(place.getStatus(), existing.getStatus()));
        } else {
            place.setStatus("pending");
        }

        boolean ok = placeDAO.updatePlace(place);
        return ok ? null : "Không thể cập nhật địa điểm. Vui lòng thử lại.";
    }

    public boolean updatePlaceStatus(int placeId, String status) throws SQLException {
        String normalized = normalizeStatus(status, "");
        if (placeId <= 0 || normalized.isEmpty()) {
            return false;
        }
        return placeDAO.updatePlaceStatus(placeId, normalized);
    }

    public boolean deletePlace(int placeId) throws SQLException {
        if (placeId <= 0) {
            return false;
        }
        return placeDAO.deletePlace(placeId);
    }

    public int countByStatus(String status) throws SQLException {
        return placeDAO.countByStatus(status);
    }

    private String validatePlaceFields(Place place) {
        if (place == null) {
            return "Dữ liệu địa điểm không hợp lệ.";
        }
        if (ValidationUtil.isBlank(place.getTitle())) {
            return "Tên địa điểm không được để trống.";
        }
        if (place.getTitle().trim().length() > 200) {
            return "Tên địa điểm tối đa 200 ký tự.";
        }
        if (place.getProvinceId() <= 0) {
            return "Vui lòng chọn tỉnh / thành phố.";
        }
        if (place.getCategoryId() <= 0) {
            return "Vui lòng chọn danh mục du lịch.";
        }
        if (ValidationUtil.isBlank(place.getDescription())) {
            return "Mô tả chi tiết địa điểm không được để trống.";
        }
        return null;
    }

    private String normalizeStatus(String status, String fallback) {
        String s = ValidationUtil.safeTrim(status);
        if ("pending".equals(s) || "approved".equals(s) || "rejected".equals(s)) {
            return s;
        }
        return fallback;
    }
}
