String removeDiacritics(String str) {
  const withDiacritics =
      'ÀÁÂÃÄÅÆÇÈÉÊËÌÍÎÏÐÑÒÓÔÕÖØÙÚÛÜÝàáâãäåæçèéêëìíîïðñòóôõöøùúûüýÿĐđĂăÂâÊêÔôƠơƯư';
  const withoutDiacritics =
      'AAAAAAAECEEEEIIIIDNOOOOOOUUUUYaaaaaaaeceeeeiiiidnoooooouuuuyyDdAaAaEeOoOoUu';

  for (int i = 0; i < withDiacritics.length; i++) {
    str = str.replaceAll(withDiacritics[i], withoutDiacritics[i]);
  }
  return str;
}
