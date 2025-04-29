Feature: Positive test cases for REM API
  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    * table events
      | event        | divisionID | storeID | activeFlag | facilityID |
      | 'REM_UPSERT' | '989'      | '98989' | 'N'        | '12346lol' |
      | 'REM_UPSERT' | '989'      | '98989' | 'Y'        | ''         |
      | 'REM_UPSERT' | '98'       | '98988' | 'N'        | '99997'    |
      | 'REM_UPSERT' | '9899'     | '98988' | 'Y'        | '99997'    |
      | 'REM_UPSERT' | ''         | '98988' | 'Y'        | '99997'    |
      | 'REM_UPSERT' | '989'      | '989888'| 'N'        | '99997'    |
      | 'REM_UPSERT' | '989'      | '9898'  | 'Y'        | '99997'    |
      | 'REM_UPSERT' | '989'      | ''      | 'N'        | '99997'    |

    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  #----------------------------------------------------Scenario 1 to 5----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @regression
  Scenario Outline:

    Given url non_posh_host + 'facility/subscriber'
    And header Content-Type = 'application/json'
    And request payloads_array[<payload_number>]
    When method Post
    Then status 400

    #Validations of error message given by the API
    And match response.responseStatus == <responseStatus>
    And match response.responseMessage == <responseMessage>


Examples:
| responseStatus | responseMessage                                                                                | payload_number |
| "BAD_REQUEST"  | "###Exception Occurred while validating and saving REM data###  : C1017 : INVALID FACILITY ID" | 0              |
| "BAD_REQUEST"  | "###Exception Occurred while validating and saving REM data###  : C1017 : INVALID FACILITY ID" | 1              |
| "BAD_REQUEST"  | "###Exception Occurred while validating and saving REM data###  : C1003 : INVALID DIVISION"    | 2              |
| "BAD_REQUEST"  | "###Exception Occurred while validating and saving REM data###  : C1003 : INVALID DIVISION"    | 3              |
| "BAD_REQUEST"  | "###Exception Occurred while validating and saving REM data###  : C1003 : INVALID DIVISION"    | 4              |
| "BAD_REQUEST"  | "###Exception Occurred while validating and saving REM data###  : C1002 : INVALID STORE"       | 5              |
| "BAD_REQUEST"  | "###Exception Occurred while validating and saving REM data###  : C1002 : INVALID STORE"       | 6              |
| "BAD_REQUEST"  | "###Exception Occurred while validating and saving REM data###  : C1002 : INVALID STORE"       | 7              |