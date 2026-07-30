import '../models/listing_model.dart';
import '../services/remote/api_service.dart';
import '../services/local/local_service.dart';

class ListingRepository {
  final ApiService _apiService;
  final LocalService _localService;

  ListingRepository(this._apiService, this._localService);

  Future<List<ListingModel>> getListings({
    String? province,
    String? species,
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cachedJson = await _localService.getCachedListings();
      if (cachedJson.isNotEmpty) {
        return cachedJson.map((json) => ListingModel.fromJson(json)).toList();
      }
    }

    final response = await _apiService.get(
      '/listings',
      queryParameters: {
        if (province != null && province.isNotEmpty) 'province': province,
        if (species != null && species.isNotEmpty) 'species': species,
      },
    );
    final List<dynamic> data = _apiService.parseData<List<dynamic>>(response);
    final listings = data.map((json) => ListingModel.fromJson(json)).toList();

    await _localService.saveListings(listings.map((e) => e.toJson()).toList());

    return listings;
  }

  Future<ListingModel> getListingDetail(String id) async {
    final response = await _apiService.get('/listings/$id');
    final data = _apiService.parseData<Map<String, dynamic>>(response);
    return ListingModel.fromJson(data);
  }

  Future<ListingModel> createListing(ListingModel listing) async {
    try {
      final requestData = {
        'title': listing.title,
        'category': listing.category.name,
        'species': listing.species,
        'province': listing.province,
        'sizeMin': listing.sizeMin,
        'sizeMax': listing.sizeMax,
        'pricePerFish': listing.pricePerFish,
        'estimatedQuantity': listing.estimatedQuantity,
        'description': listing.description,
        'imageUrls': listing.imageUrls,
        'thumbnailUrl': listing.thumbnailUrl,
      };
      final response = await _apiService.post('/listings', data: requestData);
      if (response.data['status'] == 'success') {
        return ListingModel.fromJson(response.data['data']);
      } else {
        throw Exception(response.data['message'] ?? 'Failed to create listing');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<ListingModel>> getSellerListings() async {
    final response = await _apiService.get('/listings/my-listings');
    final List<dynamic> data = _apiService.parseData<List<dynamic>>(response);
    return data.map((json) => ListingModel.fromJson(json)).toList();
  }

  Future<ListingModel> updatePrice(String id, double price) async {
    final response = await _apiService.patch('/listings/$id/price', data: {'price': price});
    final data = _apiService.parseData<Map<String, dynamic>>(response);
    return ListingModel.fromJson(data);
  }

  Future<ListingModel> updateListing(String id, ListingModel listing) async {
    final requestData = {
      'title': listing.title,
      'category': listing.category.name,
      'species': listing.species,
      'province': listing.province,
      'sizeMin': listing.sizeMin,
      'sizeMax': listing.sizeMax,
      'pricePerFish': listing.pricePerFish,
      'estimatedQuantity': listing.estimatedQuantity,
      'description': listing.description,
      'imageUrls': listing.imageUrls,
      'thumbnailUrl': listing.thumbnailUrl,
    };
    final response = await _apiService.put('/listings/$id', data: requestData);
    final data = _apiService.parseData<Map<String, dynamic>>(response);
    return ListingModel.fromJson(data);
  }

  Future<void> deleteListing(String id) async {
    final response = await _apiService.delete('/listings/$id');
    _apiService.parseData<dynamic>(response);
  }

  Future<List<ListingModel>> getPendingListings() async {
    try {
      final response = await _apiService.get('/admin/listings/pending');
      final List<dynamic> data = _apiService.parseData<List<dynamic>>(response);
      return data.map((json) => ListingModel.fromJson(json)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<void> moderateListing(String id, ListingStatus status, String note) async {
    final response = await _apiService.put('/admin/listings/$id/moderate', data: {
      'moderationStatus': status.name,
      'moderationNote': note,
    });
    _apiService.parseData<dynamic>(response);
  }
}
