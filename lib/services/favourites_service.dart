import 'package:animeproject/core/cache_helper.dart';

class FavouritesService{
  String _keyFor(String username)=>"favourites_$username";
  Future<Set<String>> getFavourites(String username) async {
    final key =_keyFor(username);
    final list =Cachehelper.getStringListValue(key: key);
    return list.toSet();
  }
  Future<void> toggleFavourite(String username,String animeId)async {
    final key = _keyFor(username);
    final list =Cachehelper.getStringListValue(key: key);
    if(list.contains(animeId)){
      list.remove(animeId);
    }else {
      list.add(animeId);
    }
    await Cachehelper.setStringListValue(key: key, value: list);
  }

  Future<void>removeFavourite(String username ,String animeId)async{
    final key = _keyFor(username);
    final list =Cachehelper.getStringListValue(key: key);
    list.remove(animeId);
    await Cachehelper.setStringListValue(key: key, value: list);
  }
}