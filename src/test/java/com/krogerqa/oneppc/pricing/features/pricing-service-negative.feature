Feature: Negative Scenarios fort Azure Pricing Service
  Background:
    * configure ssl = true
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')
    #Read and mock the test payload
    * table events
      | event                               | upc             | division      | store         | regularPrice  | promoPrice    | promoNFor     | maxCpnQty     | cpnNo           | referencePriceAmt | loyaltyFlag   | labelCode    | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate  | itemIds            | linkedOffer   | effDate       | transactionDate | giveAllPrices | level         | handoffZipCode |
      | 'UPSERT_PRICE_INFO'                 | '0019235703713' | '#notpresent' | '#notpresent' | 22.95         | '#notpresent' | '#notpresent' | null          | '0010000010375' | '0.0'             | null          | 'R018'       | 0             | null          | null          | 5             | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'      | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'UPSERT_PRICE_INFO'                 | '0019235703714' | '#notpresent' | '#notpresent' | 3.50          | '#notpresent' | '#notpresent' | null          | '0010000010375' | '0.0'             | null          | 'R018'       | 0             | null          | null          | 5             | '#notpresent' | '#notpresent'      | '#notpresent'        | '#notpresent'      | '#notpresent' | "01/10/2025"  | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | ['0019235703717']  | '#notpresent' | '#notpresent' | '2024-01-111'   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | ['0019235703717']  | '#notpresent' | '#notpresent' | '#notpresent'   | 'fals'        | '#notpresent' | '#notpresent'  |
      | 'PRICING_SERVICE'                   | '#notpresent'   | '0145'        | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | ['0019235703717']  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '0040'        | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | ['0019235703717']  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | ['0019235703717']  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | 'stoPLre'     | '#notpresent'  |
      | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | ['00192357037180'] | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | ['0019235703713']  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | ['0019235703714']  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | '#notpresent'  |
      | 'PRICING_SERVICE'                   | '#notpresent'   | '#notpresent' | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'| '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'        | ['0019235703714']  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent' | 89765431       |

    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  @regression
  Scenario Outline: NEGATIVE / Validate Pricing Service correctky handles errors whenever we send invalid data in the request. (fields: "transactionDate", "facilityId", "giveAllPrices", "division", "store", "level", "itemIds"
    #Read and mock the test payload
    * def upc = "0019235703717"

    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request payloads_array[<payload_number>]
    When method Post
    Then status <example_status_code>

    #Validations of error message given by the API
    And match response.type == <example_type>
    And match response.title == <example_title>
    And match response.status == <example_status_code>
    And match response.detail == <example_detail>
    And match response.instance == <example_instance>

    Examples:
      | example_status_code | example_title | example_detail                | example_instance | example_type  | payload_number |
      | 400                 | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" | 2              |
      | 400                 | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" | 3              |
      | 400                 | "Bad Request" | "Invalid request content."    | "/price"         | "about:blank" | 4              |
      | 400                 | "Bad Request" | "Invalid request content."    | "/price"         | "about:blank" | 5              |
      | 400                 | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" | 6              |


  @regression
  Scenario: NEGATIVE / Validate Pricing Service correctly handles errors whenever we send an invalid upc in the request.
    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request payloads_array[7]
    When method Post
    Then status 204

  @regression
  Scenario: NEGATIVE / Validate Pricing service returns a 204 status code if the price requested doesn't exists.

    * def upc = "0019235703713"
    * def division = payloads_array[0].division
    * def store = payloads_array[0].store

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request payloads_array[8]
    When method Post
    Then status 204

  @regression
  Scenario: NEGATIVE/ Validate Pricing service returns a 400 status code with an error message as response if the transactionDate of our payload is earlier than the oldest effective date of the item

    #Read and mock the test payload
    * def upc = "0019235703714"
    * def new_price = 3.50
    * def regular_effective_date = "01/10/2025"

    * def division = payloads_array[1].division
    * def store = payloads_array[1].store
    * def effective_date = parser.parseDate(payloads_array[1].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_plus_day = parser.parseDate(payloads_array[1].effDate, "MM/dd/yyyy", "yyyy-MM-dd", 1)

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[1])

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by,sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def item_attributes_row = get[0] item_attributes_list[0:]
    * def orderBy = item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)
    * def sellBy = item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request payloads_array[9]
    When method Post
    Then status 400

    #Validations of error message given by the API

    And match response.title == "Bad Request"
    And match response.status == 400
    And match response.detail == "Transaction Date can't be before this item's oldest Effective Date"
    And match response.instance == "/price"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: NEGATIVE / Validate Pricing service returns a 400 error code if a non valid zip code is sent in the request.

    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request payloads_array[10]
    When method Post
    Then status 400

    #Validations of error message given by the API

    And match response.title == "Bad Request"
    And match response.status == 400
    And match response.detail == "Invalid request content."
    And match response.instance == "/price"