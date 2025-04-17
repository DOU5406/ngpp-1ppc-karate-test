Feature: Positive test cases for REM API
  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    * table events
      | event        | divisionID | storeID | activeFlag | facilityID |
      | 'REM_UPSERT' | '989'      | '98989' | 'Y'        | '99999'    |
      | 'REM_UPSERT' | '988'      | '98988' | 'N'        | '99998'    |
      | 'REM_UPSERT' | '988'      | '98988' | 'Y'        | '99997'    |


    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  #----------------------------------------------------Scenario 1----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @smoke @regression
  Scenario Outline: Validate REM API successfully creates a new facilityID

    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request payloads_array[<payload_number>]
    When method Post
    Then status <status_code>

    #Validations of error message given by the API
    And match response.responseStatus == <type>
    And match response.responseMessage == <title>


Examples:
| status_code | responseStatus | responseMessage                                                                                | payload_number |
| 400         | "Bad Request"  | "###Exception Occurred while validating and saving REM data###  : C1017 : INVALID FACILITY ID" | 1              |
| 400         | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" | 2              |
| 400         | "Bad Request" | "Invalid request content."    | "/price"         | "about:blank" | 3              |
| 400         | "Bad Request" | "Invalid request content."    | "/price"         | "about:blank" | 4              |
| 400                 | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" | 5              |
