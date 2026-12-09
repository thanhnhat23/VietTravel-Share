package model.bo;

import model.bean.Place;
import model.bean.User;
import model.dao.PlaceDAO;

import java.sql.SQLException;
import java.util.List;

// Temporary integration implementation on dev for TV2/UI testing (TV3 will expand full CRUD)
public class PlaceBO {

    private final PlaceDAO placeDAO = new PlaceDAO();

    public List<Place> searchApprovedPlaces(String keyword, int provinceId, int categoryId, String region)
            throws SQLException {
        return placeDAO.searchApprovedPlaces(keyword, provinceId, categoryId, region);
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
}
