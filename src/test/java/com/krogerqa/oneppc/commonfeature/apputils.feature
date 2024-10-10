Feature: application level common utilities

  Background:
    * configure ssl = true
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def current_timestamp = parser.getTimestamp()
    * def tes = 10



  Scenario: creating test data
    * def setFacilityID =
          """
             (item) => {
                        var record= [];
                        let timeGap = 0;var payload;
                        var f = calculateFacilityID(item.store,item.division)[0];
                        console.log(f);
                        return f;
              }
          """