class ApiKeys {
  // OpenWeatherMap API Key (Free)
  // Get from: https://openweathermap.org/api
  static const String openWeatherMapKey = String.fromEnvironment('openWeatherMapKey');
  
  // NewsAPI Key (Free - 100 requests/day)
  // Get from: https://newsapi.org/
  static const String newsApiKey = String.fromEnvironment('newsApiKey');
  
  // Google Custom Search API Key (Optional - 100 searches/day free)
  // Get from: https://developers.google.com/custom-search/v1/introduction
  static const String googleSearchApiKey = String.fromEnvironment('googleSearchApiKey');
  static const String googleSearchEngineId = String.fromEnvironment('googleSearchEngineId');
}

// <script async src="https://cse.google.com/cse.js?cx=f301a0bbd9e134989">
// </script>
// <div class="gcse-search"></div>