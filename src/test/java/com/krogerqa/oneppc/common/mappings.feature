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