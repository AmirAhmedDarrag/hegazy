abstract class APIPaths {
  APIPaths._();

  static const String moviePopular = '/movie/popular';
  static String movieDetails(int id) => '/movie/$id';
}
