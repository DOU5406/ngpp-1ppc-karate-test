Feature: transformation logic fields from POSH to DESP message

  Background:
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

  Scenario: transformation methods
    * def special_date_parser =
      """
      function(date, target_format) {
        if (date.contains("T00:00:00Z")) {
          var date_without_time = date.replace("T00:00:00Z", "")
          return parser.parseDate(date_without_time, "yyyy-MM-dd") + "T00:00:00.000Z"
        } else {
          return parser.parseDate(date, target_format)
        }
      }
      """

    * def format_price =
      """
      function(price) {
        if (price != null) {
          var num = Number(price);
          if (!isNaN(num)) {
            // Always round down (truncate) to two decimals
            return (Math.floor(num * 100) / 100).toFixed(2);
          }
          var price_array = price.split(".");
          if (price_array.length == 1 ) {
            return price + ".0";
          }
        }
        return price + "";
      }
      """