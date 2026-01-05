Feature: Pricing Service (Azure) for regional pricing validations
  Background:
    * configure ssl = true
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')
    * configure retry = { count: 3, interval: 500 }
    * def regional_feature_path = 'classpath:/com/krogerqa/oneppc/regional/features/'
    * def pricing_feature_path = 'classpath:/com/krogerqa/oneppc/pricing/features/'

  @regression
  Scenario: Validate regional pricing retrieved by trailer item
    * table events
      | event                     | upc             | effectiveDate                | division      | store         | transactionDate                 | itemIds           | handoffZipCode | level         | base_item_id    | trailer_item_id |
      | 'REGIONAL_REGULAR_DELETE' | '0002108103377' | parser.getDate("MM/dd/yyyy") | '#notpresent' | '#notpresent' | '#notpresent'                   | '#notpresent'     | '#notpresent'  | '#notpresent' | '#notpresent'   | '#notpresent'   |
      | 'BASE_TRAILER_DELETE'     | '#notpresent'   | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent'                   | '#notpresent'     | '#notpresent'  | '#notpresent' | '0002108103377' | '0002108133428' |
      | 'BASE_TRAILER_INSERT'     | '#notpresent'   | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent'                   | '#notpresent'     | '#notpresent'  | '#notpresent' | '0002108103377' | '0002108133428' |
      | 'REGIONAL_REGULAR'        | '0002108103377' | parser.getDate("MM/dd/yyyy") | '#notpresent' | '#notpresent' | '#notpresent'                   | '#notpresent'     | '#notpresent'  | '#notpresent' | '#notpresent'   | '#notpresent'   |
      | 'PRICING_SERVICE'         | '#notpresent'   | '#notpresent'                | null          | null          | parser.getDate("yyyy-MM-dd", 1) | ['0002108133428'] | '19703'        | 'regional'    | '#notpresent'   | '#notpresent'   |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_regional_regular_payload = payloads_array[0]
    * def base_trailer_delete = payloads_array[1]
    * def base_trailer_insert = payloads_array[2]
    * def upsert_regional_regular_payload = payloads_array[3]
    * def pricing_svc_payload = payloads_array[4]

    * def upc = delete_regional_regular_payload.upc
    * def trailer_item = pricing_svc_payload.filter.itemIds[0]
    * def clusterCode = upsert_regional_regular_payload.clusterCode
    * def new_price = upsert_regional_regular_payload.regularPrice
    * def effective_date = parser.parseDate(upsert_regional_regular_payload.effectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Setting up test data
    * karate.call(test_data_generator_path, { events: [delete_regional_regular_payload, base_trailer_delete, base_trailer_insert, upsert_regional_regular_payload] })

    #Get orderBy and sell_By from one_ppc_item_attributes table
    * def item_attributes_row = karate.call(cassandra_path + '@select_item_attributes', {"item_id": upc}).item_attributes_row
    * def orderBy = item_attributes_row.order_by
    * def orderByLowerCase = orderBy ? karate.lowerCase(orderBy) : ''
    * def sellBy = item_attributes_row.sell_by
    * def sellByLowerCase = sellBy ? karate.lowerCase(sellBy) : ''

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == trailer_item
    And match pricingServiceResponse.regional.clusterCode == clusterCode
    And match pricingServiceResponse.regional.regular.nFor.count == 1
    And match pricingServiceResponse.regional.regular.nFor.price == +new_price
    And match pricingServiceResponse.regional.regular.unitPrice == +new_price
    And match pricingServiceResponse.regional.promo == null
    And match pricingServiceResponse.regional.linkedOfferCode == ''
    And match pricingServiceResponse.regional.orderByDsc == ''
    And match pricingServiceResponse.regional.sellByDsc == ''
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.regional.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.regional.expirationDate == null
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.regional.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.regional.upcType == 'TRAILER'

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call(test_data_generator_path, { events: [delete_regional_regular_payload, base_trailer_delete] })

  @regression
  Scenario: Validate regional pricing for base Item
    * table events
      | event                     | upc             | effectiveDate                | division      | store         | itemIds           | transactionDate                 | handoffZipCode | level         |
      | 'REGIONAL_REGULAR_DELETE' | '0087999900462' | parser.getDate("MM/dd/yyyy") | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                   | '#notpresent'  | '#notpresent' |
      | 'REGIONAL_REGULAR'        | '0087999900462' | parser.getDate("MM/dd/yyyy") | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'                   | '#notpresent'  | '#notpresent' |
      | 'PRICING_SERVICE'         | '#notpresent'   | '#notpresent'                | null          | null          | ['0087999900462'] | parser.getDate("yyyy-MM-dd", 1) | '19703'        | 'regional'    |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_regional_regular_payload = payloads_array[0]
    * def upsert_regional_regular_payload = payloads_array[1]
    * def pricing_svc_payload = payloads_array[2]

    * def upc = upsert_regional_regular_payload.upc
    * def trailer_item = pricing_svc_payload.filter.itemIds[0]
    * def clusterCode = upsert_regional_regular_payload.clusterCode
    * def new_price = upsert_regional_regular_payload.regularPrice
    * def effective_date = parser.parseDate(upsert_regional_regular_payload.effectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call(test_data_generator_path, { events: [delete_regional_regular_payload, upsert_regional_regular_payload] })

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response[0]

    Then match pricingServiceResponse.itemId == upc
    And match pricingServiceResponse.regional.clusterCode == clusterCode
    And match pricingServiceResponse.regional.regular.nFor.count == 1
    And match pricingServiceResponse.regional.regular.nFor.price == +new_price
    And match pricingServiceResponse.regional.regular.unitPrice == +new_price
    And match pricingServiceResponse.regional.promo == null
    And match pricingServiceResponse.regional.linkedOfferCode == ''
    And match pricingServiceResponse.regional.orderByDsc == ''
    And match pricingServiceResponse.regional.sellByDsc == ''
    * def actual_effective_date = parser.parseDate(pricingServiceResponse.regional.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse.regional.expirationDate == null
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse.regional.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse.regional.upcType == 'BASE'

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call(test_data_generator_path, { events: [delete_regional_regular_payload] })

  @regression
  Scenario: Validate regional pricing for both base and trailer items
    * table events
      | event                     | upc             | effectiveDate                | store         | regularPrice  | effDate       | transactionDate                 | itemIds                           | handoffZipCode | level         | base_item_id    | trailer_item_id |
      | 'REGIONAL_REGULAR_DELETE' | '0001111018193' | parser.getDate("MM/dd/yyyy") | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '#notpresent'   | '#notpresent'   |
      | 'REGIONAL_REGULAR_DELETE' | '0085007400566' | parser.getDate("MM/dd/yyyy") | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '#notpresent'   | '#notpresent'   |
      | 'BASE_TRAILER_DELETE'     | '#notpresent'   | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '0001111018193' | '0008339100349' |
      | 'BASE_TRAILER_DELETE'     | '#notpresent'   | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '0085007400566' | '0068692444662' |
      | 'BASE_TRAILER_INSERT'     | '#notpresent'   | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '0001111018193' | '0008339100349' |
      | 'BASE_TRAILER_INSERT'     | '#notpresent'   | '#notpresent'                | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '0085007400566' | '0068692444662' |
      | 'REGIONAL_REGULAR'        | '0001111018193' | parser.getDate("MM/dd/yyyy") | '#notpresent' | '9.99'        | '#notpresent' | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '#notpresent'   | '#notpresent'   |
      | 'REGIONAL_REGULAR'        | '0085007400566' | parser.getDate("MM/dd/yyyy") | '#notpresent' | '5.15'        | '#notpresent' | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '#notpresent'   | '#notpresent'   |
      | 'PRICING_SERVICE'         | '#notpresent'   | '#notpresent'                | null          | '#notpresent' | '#notpresent' | parser.getDate("yyyy-MM-dd", 1) | ['0001111018193','0068692444662'] | '19703'        | 'regional'    | '#notpresent'   | '#notpresent'   |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_regional_regular_payload_1 = payloads_array[0]
    * def delete_regional_regular_payload_2 = payloads_array[1]
    * def base_trailer_delete_1 = payloads_array[2]
    * def base_trailer_delete_2 = payloads_array[3]
    * def base_trailer_insert_1 = payloads_array[4]
    * def base_trailer_insert_2 = payloads_array[5]
    * def upsert_regional_regular_payload_1 = payloads_array[6]
    * def upsert_regional_regular_payload_2 = payloads_array[7]
    * def pricing_svc_payload = payloads_array[8]

    * def upc_1 = upsert_regional_regular_payload_1.upc
    * def upc_2 = upsert_regional_regular_payload_2.upc
    * def trailer_1 = base_trailer_insert_1.trailer_item_id
    * def trailer_2 = base_trailer_insert_2.trailer_item_id
    * def clusterCode = upsert_regional_regular_payload_1.clusterCode
    * def new_price_1 = upsert_regional_regular_payload_1.regularPrice
    * def new_price_2 = upsert_regional_regular_payload_2.regularPrice
    * def effective_date = parser.parseDate(upsert_regional_regular_payload_1.effectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call(test_data_generator_path, { events: [delete_regional_regular_payload_1, delete_regional_regular_payload_2, base_trailer_delete_1, base_trailer_delete_2, base_trailer_insert_1, base_trailer_insert_2, upsert_regional_regular_payload_1, upsert_regional_regular_payload_2] })

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response
    * def pricingServiceResponse_base = pricingServiceResponse.filter(row => row.itemId == upc_1)[0]

    #Validate Pricing Service response
    Then match pricingServiceResponse_base.itemId == upc_1
    And match pricingServiceResponse_base.regional.clusterCode == clusterCode
    And match pricingServiceResponse_base.regional.regular.nFor.count == 1
    And match pricingServiceResponse_base.regional.regular.nFor.price == +new_price_1
    And match pricingServiceResponse_base.regional.regular.unitPrice == +new_price_1
    And match pricingServiceResponse_base.regional.promo == null
    And match pricingServiceResponse_base.regional.linkedOfferCode == ''
    And match pricingServiceResponse_base.regional.orderByDsc == 'UNIT'
    And match pricingServiceResponse_base.regional.sellByDsc == 'UNIT'
    * def actual_effective_date = parser.parseDate(pricingServiceResponse_base.regional.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse_base.regional.expirationDate == null
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse_base.regional.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse_base.regional.upcType == 'BASE'

    * def pricingServiceResponse_trailer = pricingServiceResponse.filter(row => row.itemId == trailer_2)[0]
    And match pricingServiceResponse_trailer.itemId == trailer_2
    And match pricingServiceResponse_trailer.regional.clusterCode == clusterCode
    And match pricingServiceResponse_trailer.regional.regular.nFor.count == 1
    And match pricingServiceResponse_trailer.regional.regular.nFor.price == +new_price_2
    And match pricingServiceResponse_trailer.regional.regular.unitPrice == +new_price_2
    And match pricingServiceResponse_trailer.regional.promo == null
    And match pricingServiceResponse_trailer.regional.linkedOfferCode == ''
    And match pricingServiceResponse_trailer.regional.orderByDsc == ''
    And match pricingServiceResponse_trailer.regional.sellByDsc == ''
    * def actual_effective_date = parser.parseDate(pricingServiceResponse_trailer.regional.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse_trailer.regional.expirationDate == null
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse_base.regional.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse_trailer.regional.upcType == 'TRAILER'

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call(test_data_generator_path, { events: [delete_regional_regular_payload_1, delete_regional_regular_payload_2, base_trailer_delete_1, base_trailer_delete_2] })

  @regression
  Scenario: Validate regional prcing for 2 trailer items linked to base item
    * table events
      | event                     | upc             | store         | effectiveDate                | regularPrice  | transactionDate                 | itemIds                           | handoffZipCode | level         | base_item_id    | trailer_item_id |
      | 'REGIONAL_REGULAR_DELETE' | '0005465210354' | '#notpresent' | parser.getDate("MM/dd/yyyy") | '#notpresent' | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '#notpresent'   | '#notpresent'   |
      | 'REGIONAL_REGULAR_DELETE' | '0007654940049' | '#notpresent' | parser.getDate("MM/dd/yyyy") | '#notpresent' | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '#notpresent'   | '#notpresent'   |
      | 'BASE_TRAILER_DELETE'     | '#notpresent'   | '#notpresent' | '#notpresent'                | '#notpresent' | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '0005465210354' | '0068692433109' |
      | 'BASE_TRAILER_DELETE'     | '#notpresent'   | '#notpresent' | '#notpresent'                | '#notpresent' | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '0007654940049' | '0068692455755' |
      | 'BASE_TRAILER_INSERT'     | '#notpresent'   | '#notpresent' | '#notpresent'                | '#notpresent' | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '0005465210354' | '0068692433109' |
      | 'BASE_TRAILER_INSERT'     | '#notpresent'   | '#notpresent' | '#notpresent'                | '#notpresent' | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '0007654940049' | '0068692455755' |
      | 'REGIONAL_REGULAR'        | '0005465210354' | '#notpresent' | parser.getDate("MM/dd/yyyy") | '7.50'        | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '#notpresent'   | '#notpresent'   |
      | 'REGIONAL_REGULAR'        | '0007654940049' | '#notpresent' | parser.getDate("MM/dd/yyyy") | '14.25'       | '#notpresent'                   | '#notpresent'                     | '#notpresent'  | '#notpresent' | '#notpresent'   | '#notpresent'   |
      | 'PRICING_SERVICE'         | '#notpresent'   | null          | '#notpresent'                | '#notpresent' | parser.getDate("yyyy-MM-dd", 1) | ['0068692433109','0068692455755'] | '19703'        | 'regional'    | '#notpresent'   | '#notpresent'   |
    * def payloads_array = karate.call(payload_generator_path + '@test_data_generator', { data: { events: events } }).final_payloads

    * def delete_regional_regular_payload_1 = payloads_array[0]
    * def delete_regional_regular_payload_2 = payloads_array[1]
    * def base_trailer_delete_1 = payloads_array[2]
    * def base_trailer_delete_2 = payloads_array[3]
    * def base_trailer_insert_1 = payloads_array[4]
    * def base_trailer_insert_2 = payloads_array[5]
    * def upsert_regional_regular_payload_1 = payloads_array[6]
    * def upsert_regional_regular_payload_2 = payloads_array[7]
    * def pricing_svc_payload = payloads_array[8]

    * def upc_1 = upsert_regional_regular_payload_1.upc
    * def upc_2 = upsert_regional_regular_payload_2.upc
    * def trailer_1 = pricing_svc_payload.filter.itemIds[0]
    * def trailer_2 = pricing_svc_payload.filter.itemIds[1]
    * def clusterCode = upsert_regional_regular_payload_1.clusterCode
    * def new_price_1 = upsert_regional_regular_payload_1.regularPrice
    * def new_price_2 = upsert_regional_regular_payload_2.regularPrice
    * def effective_date = parser.parseDate(upsert_regional_regular_payload_1.effectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call(test_data_generator_path, { events: [delete_regional_regular_payload_1, delete_regional_regular_payload_2, base_trailer_delete_1, base_trailer_delete_2, base_trailer_insert_1, base_trailer_insert_2, upsert_regional_regular_payload_1, upsert_regional_regular_payload_2] })

    #Produce pricing service call and store Pricing Service response in a variable
    When def pricingServiceCall = karate.call(pricing_feature_path + 'pricing-service-call.feature', pricing_svc_payload)
    And def pricingServiceResponse = pricingServiceCall.response
    * def pricingServiceResponse_trailer = pricingServiceResponse.filter(row => row.itemId == trailer_1)[0]

    #Validate Pricing Service response
    Then match pricingServiceResponse_trailer.itemId == trailer_1
    And match pricingServiceResponse_trailer.regional.clusterCode == clusterCode
    And match pricingServiceResponse_trailer.regional.regular.nFor.count == 1
    And match pricingServiceResponse_trailer.regional.regular.nFor.price == +new_price_1
    And match pricingServiceResponse_trailer.regional.regular.unitPrice == +new_price_1
    And match pricingServiceResponse_trailer.regional.promo == null
    And match pricingServiceResponse_trailer.regional.linkedOfferCode == ''
    And match pricingServiceResponse_trailer.regional.orderByDsc == ''
    And match pricingServiceResponse_trailer.regional.sellByDsc == ''
    * def actual_effective_date = parser.parseDate(pricingServiceResponse_trailer.regional.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse_trailer.regional.expirationDate == null
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse_trailer.regional.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse_trailer.regional.upcType == 'TRAILER'

    * def pricingServiceResponse_trailer = pricingServiceResponse.filter(row => row.itemId == trailer_2)[0]
    And match pricingServiceResponse_trailer.itemId == trailer_2
    And match pricingServiceResponse_trailer.regional.clusterCode == clusterCode
    And match pricingServiceResponse_trailer.regional.regular.nFor.count == 1
    And match pricingServiceResponse_trailer.regional.regular.nFor.price == +new_price_2
    And match pricingServiceResponse_trailer.regional.regular.unitPrice == +new_price_2
    And match pricingServiceResponse_trailer.regional.promo == null
    And match pricingServiceResponse_trailer.regional.linkedOfferCode == ''
    And match pricingServiceResponse_trailer.regional.orderByDsc == ''
    And match pricingServiceResponse_trailer.regional.sellByDsc == ''
    * def actual_effective_date = parser.parseDate(pricingServiceResponse_trailer.regional.effectiveDate, "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse_trailer.regional.expirationDate == null
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse_trailer.regional.modifiedTS, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse_trailer.regional.upcType == 'TRAILER'

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call(test_data_generator_path, { events: [delete_regional_regular_payload_1, delete_regional_regular_payload_2, base_trailer_delete_1, base_trailer_delete_2] })