Feature: Positive test cases for Regional Regular
  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    * table events
      | event              | upc             | clusterCode | regularPrice | quantity | effectiveDate | weightFlag |
      | 'REGIONAL_REGULAR' | '1212202400000' | '42352'     | 21.95        | 1        | '12/12/2024'  | 'Y'        |
      | 'REGIONAL_REGULAR' | '1212202400001' | '42366'     | 2            | 2        | '12/16/2024'  | 'Y'        |
      | 'REGIONAL_REGULAR' | '1212202400002' | '42405'     | 15.1         | 1        | '12/01/2024'  | 'Y'        |
      | 'REGIONAL_REGULAR' | '1212202400002' | '42405'     | 17.5         | 1        | '12/04/2024'  | 'N'        |
      | 'REGIONAL_REGULAR' | '1212202400002' | '42405'     | 18           | 1        | '12/08/2024'  | 'Y'        |


    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  #----------------------------------------------------Scenario 1----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @smoke @regression @maintenance
  Scenario: Validate Regional Regular with Retail Price is working as expected
    Given karate.log(payloads_array[0])
    * def upc = payloads_array[0].upc
    * def clusterCode = payloads_array[0].clusterCode
    * def effective_date = parser.parseDate(payloads_array[0].effectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc, "clusterCode": clusterCode, "effectiveDate": payloads_array[0].effectiveDate})

    #Produce REGIONAL_REGULAR in desp
    When karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[0])

    #Validate record was successfully inserted into regional_regular_reference_stage table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd", "yyyy-MM-dd'T'00:00:00'Z'")
    And def regionalReference_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_regional_regular_reference_stage', {"cluster_code": clusterCode, "item_id": upc, "effective_date": effective_date_tmp}).regional_regular_reference_stage_row

    Then match regionalReference_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(regionalReference_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match regionalReference_prices_row.cluster_code == clusterCode
    * def actual_regional_effective_date = parser.parseDate(regionalReference_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regional_effective_date == effective_date
    And match regionalReference_prices_row.event_type_txt == "null"
    And match regionalReference_prices_row.regular_nfor_cnt == payloads_array[0].quantity
    And match regionalReference_prices_row.regular_nfor_price_amt == payloads_array[0].regularPrice

    #Validate record was successfully inserted into regional_combined_prices table
    And def regionalCombined_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_regional_combined_prices', {"cluster_code": clusterCode, "item_id": upc, "effective_date": effective_date_tmp}).regional_combined_prices_row

    Then match regionalCombined_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(regionalCombined_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match regionalCombined_prices_row.cluster_code == clusterCode
    * def actual_regional_effective_date = parser.parseDate(regionalCombined_prices_row.effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regional_effective_date == effective_date
    And match regionalCombined_prices_row.event_type == "null"
    And match regionalCombined_prices_row.regular_nfor_cnt == payloads_array[0].quantity
    And match regionalCombined_prices_row.regular_nfor_price_amt == payloads_array[0].regularPrice

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc, "clusterCode": clusterCode, "effectiveDate": payloads_array[0].effectiveDate})

  #----------------------------------------------------Scenario 2----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @smoke @regression @maintenance
  Scenario: Validate Regional Regular with Retail Price
    Given karate.log(payloads_array[1])
    * def upc = payloads_array[1].upc
    * def clusterCode = payloads_array[1].clusterCode
    * def price = payloads_array[1].regularPrice
    * def quantity = payloads_array[1].quantity
    * def effective_date = parser.parseDate(payloads_array[1].effectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc, "clusterCode": clusterCode, "effectiveDate": payloads_array[1].effectiveDate})

    #Produce REGIONAL_REGULAR in desp
    When karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[1])

    #Validate record was successfully inserted into regional_regular_reference_stage table
    * def effective_date_tmp = parser.parseDate(effective_date, "yyyy-MM-dd","yyyy-MM-dd'T'00:00:00'Z'")
    And def regionalReference_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_regional_regular_reference_stage', {"cluster_code": clusterCode, "item_id": upc, "effective_date": effective_date_tmp}).regional_regular_reference_stage_row

    Then match regionalReference_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(regionalReference_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match regionalReference_prices_row.cluster_code == clusterCode
    * def actual_regional_effective_date = parser.parseDate(regionalReference_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regional_effective_date == effective_date
    And match regionalReference_prices_row.event_type_txt == "null"
    And match regionalReference_prices_row.regular_nfor_cnt == quantity
    And match regionalReference_prices_row.regular_nfor_price_amt == price

    #Validate record was successfully inserted into regional_combined_prices table
    And def regionalCombined_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_regional_combined_prices', {"cluster_code": clusterCode, "item_id": upc, "effective_date": effective_date_tmp}).regional_combined_prices_row

    Then match regionalCombined_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(regionalCombined_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match regionalCombined_prices_row.cluster_code == clusterCode
    * def actual_regional_effective_date = parser.parseDate(regionalCombined_prices_row.effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regional_effective_date == effective_date
    And match regionalCombined_prices_row.event_type == "null"
    And match regionalCombined_prices_row.regular_nfor_cnt == quantity
    And match regionalCombined_prices_row.regular_nfor_price_amt == price

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc, "clusterCode": clusterCode, "effectiveDate": payloads_array[1].effectiveDate})

  #----------------------------------------------------Scenario 3----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @regression @maintenance
  Scenario: Validate Regional Regular with Retail Price
    Given karate.log(payloads_array[2])
    And karate.log(payloads_array[3])
    And karate.log(payloads_array[4])

    * def upc = payloads_array[2].upc
    * def clusterCode = payloads_array[2].clusterCode
    * def price1 = payloads_array[2].regularPrice
    * def quantity1 = payloads_array[2].quantity
    * def effective_date1 = parser.parseDate(payloads_array[2].effectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def price2 = payloads_array[3].regularPrice
    * def quantity2 = payloads_array[3].quantity
    * def effective_date2 = parser.parseDate(payloads_array[3].effectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def price3 = payloads_array[4].regularPrice
    * def quantity3 = payloads_array[4].quantity
    * def effective_date3 = parser.parseDate(payloads_array[4].effectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc, "clusterCode": clusterCode, "effectiveDate": payloads_array[2].effectiveDate})
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc, "clusterCode": clusterCode, "effectiveDate": payloads_array[4].effectiveDate})
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc, "clusterCode": clusterCode, "effectiveDate": payloads_array[3].effectiveDate})

    #Produce REGIONAL_REGULAR in desp
    When karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[2])
    And karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[3])
    And karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', payloads_array[4])

    #Validate first record was successfully inserted into regional_regular_reference_stage table
    * def effective_date_tmp = parser.parseDate(effective_date1, "yyyy-MM-dd","yyyy-MM-dd'T'00:00:00'Z'")
    And def regionalReference_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_regional_regular_reference_stage', {"cluster_code": clusterCode, "item_id": upc, "effective_date": effective_date_tmp}).regional_regular_reference_stage_row

    Then match regionalReference_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(regionalReference_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match regionalReference_prices_row.cluster_code == clusterCode
    * def actual_regional_effective_date = parser.parseDate(regionalReference_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regional_effective_date == effective_date1
    And match regionalReference_prices_row.event_type_txt == "null"
    And match regionalReference_prices_row.regular_nfor_cnt == quantity1
    And match regionalReference_prices_row.regular_nfor_price_amt == price1

    #Validate record was successfully inserted into regional_combined_prices table
    And def regionalCombined_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_regional_combined_prices', {"cluster_code": clusterCode, "item_id": upc, "effective_date": effective_date_tmp}).regional_combined_prices_row

    Then match regionalCombined_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(regionalCombined_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match regionalCombined_prices_row.cluster_code == clusterCode
    * def actual_regional_effective_date = parser.parseDate(regionalCombined_prices_row.effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regional_effective_date == effective_date1
    And match regionalCombined_prices_row.event_type == "null"
    And match regionalCombined_prices_row.regular_nfor_cnt == quantity1
    And match regionalCombined_prices_row.regular_nfor_price_amt == price1

     #Validate second record was successfully inserted into regional_regular_reference_stage table
    * def effective_date_tmp = parser.parseDate(effective_date2, "yyyy-MM-dd","yyyy-MM-dd'T'00:00:00'Z'")
    And def regionalReference_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_regional_regular_reference_stage', {"cluster_code": clusterCode, "item_id": upc, "effective_date": effective_date_tmp}).regional_regular_reference_stage_row

    Then match regionalReference_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(regionalReference_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match regionalReference_prices_row.cluster_code == clusterCode
    * def actual_regional_effective_date = parser.parseDate(regionalReference_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regional_effective_date == effective_date2
    And match regionalReference_prices_row.event_type_txt == "null"
    And match regionalReference_prices_row.regular_nfor_cnt == quantity2
    And match regionalReference_prices_row.regular_nfor_price_amt == price2

    #Validate record was successfully inserted into regional_combined_prices table
    And def regionalCombined_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_regional_combined_prices', {"cluster_code": clusterCode, "item_id": upc, "effective_date": effective_date_tmp}).regional_combined_prices_row

    Then match regionalCombined_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(regionalCombined_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match regionalCombined_prices_row.cluster_code == clusterCode
    * def actual_regional_effective_date = parser.parseDate(regionalCombined_prices_row.effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regional_effective_date == effective_date2
    And match regionalCombined_prices_row.event_type == "null"
    And match regionalCombined_prices_row.regular_nfor_cnt == quantity2
    And match regionalCombined_prices_row.regular_nfor_price_amt == price2

    #Validate Third record was successfully inserted into regional_regular_reference_stage table
    * def effective_date_tmp = parser.parseDate(effective_date3, "yyyy-MM-dd","yyyy-MM-dd'T'00:00:00'Z'")
    And def regionalReference_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_regional_regular_reference_stage', {"cluster_code": clusterCode, "item_id": upc, "effective_date": effective_date_tmp}).regional_regular_reference_stage_row

    Then match regionalReference_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(regionalReference_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match regionalReference_prices_row.cluster_code == clusterCode
    * def actual_regional_effective_date = parser.parseDate(regionalReference_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regional_effective_date == effective_date3
    And match regionalReference_prices_row.event_type_txt == "null"
    And match regionalReference_prices_row.regular_nfor_cnt == quantity3
    And match regionalReference_prices_row.regular_nfor_price_amt == price3

    #Validate record was successfully inserted into regional_combined_prices table
    And def regionalCombined_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_regional_combined_prices', {"cluster_code": clusterCode, "item_id": upc, "effective_date": effective_date_tmp}).regional_combined_prices_row

    Then match regionalCombined_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(regionalCombined_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match regionalCombined_prices_row.cluster_code == clusterCode
    * def actual_regional_effective_date = parser.parseDate(regionalCombined_prices_row.effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regional_effective_date == effective_date3
    And match regionalCombined_prices_row.event_type == "null"
    And match regionalCombined_prices_row.regular_nfor_cnt == quantity3
    And match regionalCombined_prices_row.regular_nfor_price_amt == price3

    #Cleaning out the existing data with delete_regional_regular in desp
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc, "clusterCode": clusterCode, "effectiveDate": payloads_array[2].effectiveDate})
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc, "clusterCode": clusterCode, "effectiveDate": payloads_array[4].effectiveDate})
    * karate.call('classpath:/com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": upc, "clusterCode": clusterCode, "effectiveDate": payloads_array[3].effectiveDate})

