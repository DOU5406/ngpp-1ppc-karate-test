Feature: Negative Scenarios fort Azure Pricing Service
  Background:
    * configure ssl = true
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

  @smoke1 @regression @pricing
  Scenario Outline: NEGATIVE / Validate Pricing Service correctky handles errors whenever we send invalid data in the request. (fields: "transactionDate", "facilityId", "giveAllPrices", "division", "store", "level", "itemIds"
    #Read and mock the test payload
    * def upc = "0019235703717"

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service.json')
    * set pricing_service_payload.filter.transactionDate = '<example_transaction_date>'
    * set pricing_service_payload.filter.giveAllPrices = <example_giveAllPrices>
    * set pricing_service_payload.filter.division = '<example_division>'
    * set pricing_service_payload.filter.store = '<example_store>'
    * set pricing_service_payload.filter.level = '<example_level>'
    * set pricing_service_payload.filter.itemIds[0] = upc

    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request pricing_service_payload
    When method Post
    Then status <example_status_code>

    #Validations of error message given by the API
    And match response.type == <example_type>
    And match response.title == <example_title>
    And match response.status == <example_status_code>
    And match response.detail == <example_detail>
    And match response.instance == <example_instance>

    Examples:
      | example_division | example_store | example_status_code | example_transaction_date  | example_giveAllPrices  | example_level   | example_title | example_detail                | example_instance | example_type  |
      | 014              | 00406         | 400                 | 2024-01-111               | false                  | store           | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" |
      | 014              | 00406         | 400                 | 2024-01-11                | "fals"                 | store           | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" |
      | 0145             | 00406         | 400                 | 2024-01-11                | false                  | store           | "Bad Request" | "Invalid request content."    | "/price"         | "about:blank" |
      | 014              | 0040          | 400                 | 2024-01-11                | false                  | store           | "Bad Request" | "Invalid request content."    | "/price"         | "about:blank" |
      | 014              | 00406         | 400                 | 2024-01-11                | false                  | stoPLre         | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" |


  @smoke1 @regression @pricing
  Scenario: NEGATIVE / Validate Pricing Service correctly handles errors whenever we send an invalid upc in the request.

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service.json')
    * set pricing_service_payload.filter.itemIds[0] = "00192357037180"

    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request pricing_service_payload
    When method Post
    Then status 204

  @smoke1 @regression @pricing
  Scenario Outline: NEGATIVE / Validate Pricing service returns a 204 status code if the price requested doesn't exists.

    * def upc = "0019235703713"
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service.json')
    * set pricing_service_payload.filter.giveAllPrices = <giveAllPrices>
    * set pricing_service_payload.filter.itemIds[0] = upc
    * set pricing_service_payload.filter.division = division
    * set pricing_service_payload.filter.store = store

    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request pricing_service_payload
    When method Post
    Then status 204

    Examples:
      | giveAllPrices |
      | true          |
      | false         |

  @smoke1 @regression @pricing
  Scenario: NEGATIVE/ Validate Pricing service returns a 400 status code with an error message as response if the transactionDate of our payload is earlier than the oldest effective date of the item

    #Read and mock the test payload
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * def upc = "0019235703714"
    * def new_price = 3.50
    * def regular_effective_date = "01/10/2025"

    * set upsert_price_info_payload.upc = upc
    * set upsert_price_info_payload.regularPrice = new_price
    * set upsert_price_info_payload.effDate = regular_effective_date
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def effective_date_plus_day = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", 1)

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info.feature', upsert_price_info_payload)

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

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service.json')
    * set pricing_service_payload.filter.itemIds[0] = upc
    * set pricing_service_payload.filter.division = division
    * set pricing_service_payload.filter.store = store

    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request pricing_service_payload
    When method Post
    Then status 400

    #Validations of error message given by the API

    And match response.title == "Bad Request"
    And match response.status == 400
    And match response.detail == "Transaction Date can't be before this item's oldest Effective Date"
    And match response.instance == "/price"

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info.feature', {"upc": upc, "division": division, "store": store})