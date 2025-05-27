Feature: SPA API

  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    * table events
      | event                     | upcs                 | divisionNumber | storeNumber   | priceRegular | quantity   | couponCode        | OrderBy | SellBy |
      | 'SPA_MODERNIZATION'       | '123456'             | '014'          | '00383'       |  9.95        | 1          | ''                | 'Unit'  | 'Unit' |
      | 'SPA_MODERNIZATION'       | '1234567890123456'   | '014'          | '00383'       |  9.95        | 1          | ''                | 'Unit'  | 'Unit' |
      | 'SPA_MODERNIZATION'       | '1234567890123'      | '0'            | '00383'       |  9.95        | 1          | ''                | 'Unit'  | 'Unit' |
      | 'SPA_MODERNIZATION'       | '1234567890123'      | '014'          | '00'          |  9.95        | 1          | ''                | 'Unit'  | 'Unit' |
      | 'SPA_MODERNIZATION'       | '1234567890123'      | '014'          | '00383'       |  ''          | 1          | ''                | 'Unit'  | 'Unit' |
      | 'SPA_MODERNIZATION'       | '1234567890123'      | '014'          | '00383'       |  9.95        | ''         | ''                | 'Unit'  | 'Unit' |
      | 'SPA_MODERNIZATION'       | '1234567890123'      | '014'          | '00383'       |  9.95        | 0          | ''                | 'Unit'  | 'Unit' |
      | 'SPA_MODERNIZATION'       | '1234567890123'      | '014'          | '00383'       |  ''          | 1          | ''                | 'Unit'  | 'Unit' |
      | 'SPA_MODERNIZATION'       | '1234567890123'      | '014'          | '00383'       |  0           | 1          | ''                | 'Unit'  | 'Unit' |
      | 'SPA_MODERNIZATION'       | '1234567890123'      | '014'          | '00383'       |  1           | 1          | ''                | ''      | 'Unit' |
      | 'SPA_MODERNIZATION'       | '1234567890123'      | '014'          | '00383'       |  1           | 1          | ''                | 'Unit'  | ''     |



    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  @maintenance
  Scenario Outline: SPA API Validations
    Given karate.log(<Scenario>)
    * def spaPayload = payloads_array[<id>]
    * def division = spaPayload.divisionNumber
    * def store = spaPayload.storeNumber
    * def upc = spaPayload.upcs
    Given karate.log(spaPayload)
      #Produce SPA Message
    When def spaResponse = karate.call('classpath:/com/krogerqa/oneppc/nonposh/spa/features/spa_api.feature', spaPayload)
      #Asserts
    And match spaResponse.responseStatus == <code>
    Then match spaResponse.response.responseMessage == <message>


    Examples:
      | id  |  Scenario                              | code | message                                                                                                                       |
      | 0   |  "Invalid Item Id  < 13 digits"        | 400  | "400: Bad Request SPA-VALIDATION FAILURE java.lang.Throwable: C1001 : INVALID ITEM ID"                                        |
      | 1   |  "Invalid Item Id  > 13 digits"        | 400  | "400: Bad Request SPA-VALIDATION FAILURE java.lang.Throwable: C1001 : INVALID ITEM ID"                                        |
      | 2   |  "Invalid Division < 3 digits"         | 400  | "400: Bad Request SPA-VALIDATION FAILURE java.lang.Throwable: C1003 : INVALID DIVISION"                                       |
      | 3   |  "Invalid Store    < 5 digits"         | 400  | "400: Bad Request SPA-VALIDATION FAILURE java.lang.Throwable: C1002 : INVALID STORE"                                          |
      | 5   |  "Price is Empty"                      | 400  | "{"responseStatus":"INTERNAL_SERVER_ERROR","responseMessage":"For input string: \"\""}"                                                                                                                            |
      | 6   |  "Nfor equal to 0"                     | 400  | "400: Bad Request SPA-VALIDATION FAILURE java.lang.Throwable: C1010 : REGULAR NFOR IS NULL OR LESS THAN ONE"                  |
      | 7   |  "Nfor is Empty"                       | 400  | "{"responseStatus":"INTERNAL_SERVER_ERROR","responseMessage":"For input string: \"\""}"                                                                                                                            |
      | 8   |  "Price equal to 0"                    | 400  | "400: Bad Request SPA-VALIDATION FAILURE java.lang.Throwable: C1012 : REGULAR PRICE IS NULL OR LESS THAN OR EQUALS TO ZERO"   |
      | 9   |  "Invalid Order By"                    | 400  | "{"responseStatus":"INTERNAL_SERVER_ERROR","responseMessage":"For input string: \"\""}"   |
      | 10  |  "Invalid Sell  By"                    | 400  | "{"responseStatus":"INTERNAL_SERVER_ERROR","responseMessage":"For input string: \"\""}"   |
