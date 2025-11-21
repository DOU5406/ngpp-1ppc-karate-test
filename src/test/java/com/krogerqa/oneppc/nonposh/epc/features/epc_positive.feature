Feature: Positive test cases for EPC
  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    * table events
      | event                               | upc             | division      | store         | regularPrice  | regularNFor   | promoPrice    | promoNFor     | maxCpnQty     | cpnNo         | referencePriceAmt | twoTierEligibleFlag | loyaltyFlag   | labelCode     | untFtrAm      | untPrcSizeCd  | untOvdCd      | referenceNFor | easCd         | promoEffectiveDate | promoExpirationDate | effDate       | itemId          | linkedOffer   | percentOffItems | centsOffAmount | timestamp                  |
      | 'UPSERT_PRICE_INFO'                 | '2024103100000' | '#notpresent' | '#notpresent' | 22.95         | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '0.0'             | '#notpresent'       | null          | 'R018'        | 0             | null          | null          | 5             | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_REGULAR'                    | '#notpresent'   | '014'         | '00406'       | 19.50         | 2             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2024103100000' | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024103100001' | '#notpresent' | '#notpresent' | 10.75         | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '0.0'             | '#notpresent'       | null          | 'R018'        | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_PROMO'                      | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | 7.25          | 1             | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '2024-12-31'        | '#notpresent' | '2024103100001' | '17208'       | '#notpresent'   | '#notpresent'  | "2024-10-20T09:50:59.215Z" |
      | 'UPSERT_PRICE_INFO'                 | '2024103100002' | '#notpresent' | '#notpresent' | 7.99          | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '0.0'             | '#notpresent'       | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2024103100002' | '28250'       | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024103100003' | '#notpresent' | '#notpresent' | 15.70         | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '0.0'             | '#notpresent'       | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2024103100003' | '11772'       | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_CENTSOFF_BY_LINKED_OFFER'   | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2024103100003' | '11772'       | '#notpresent'   | 0.9            | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024103100004' | '#notpresent' | '#notpresent' | 10.00         | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '0.0'             | '#notpresent'       | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2024103100004' | '18372'       | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_PERCENTOFF_BY_LINKED_OFFER' | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2024103100004' | '18372'       | '0.50'          | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024103100005' | '#notpresent' | '#notpresent' | 25.00         | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '0.0'             | '#notpresent'       | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2024103100005' | '16153'       | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_REGULAR_BY_LINKED_OFFER'    | '#notpresent'   | '014'         | '00406'       | 52.00         | 2             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2024103100005' | '16153'       | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024103100006' | '#notpresent' | '#notpresent' | 12.00         | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '0.0'             | '#notpresent'       | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2024103100006' | '18374'       | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_REGULAR_WITH_PROMO_DELETE'  | '#notpresent'   | '014'         | '00406'       | 10.99         | 1             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2024103100006' | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2024103100007' | '#notpresent' | '#notpresent' | 12.00         | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '0.0'             | '#notpresent'       | null          | '#notpresent' | 0             | null          | null          | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2024103100007' | '18373'       | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'DELETE_PROMO'                      | '#notpresent'   | '014'         | '00406'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2024103100007' | '18373'       | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2025041500000' | '014'         | '00383'       | 2.95          | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '4.51'            | '#notpresent'       | null          | 'TWTR'        | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_REGULAR'                    | '#notpresent'   | '014'         | '00383'       | 3.50          | 1             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2025041500000' | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2025041500001' | '014'         | '00383'       | 2.95          | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '4.51'            | '#notpresent'       | null          | 'TWTR'        | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_REGULAR_WITH_PROMO_DELETE'  | '#notpresent'   | '014'         | '00383'       | 1.99          | 1             | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2025041500001' | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'UPSERT_PRICE_INFO'                 | '2025041500002' | '014'         | '00383'       | 2.95          | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '4.51'            | 'Y'                 | null          | 'TWTR'        | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_PROMO'                      | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent' | 1.25          | 1             | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '2026-12-31'        | '#notpresent' | '2025041500002' | '17208'       | '#notpresent'   | '#notpresent'  | "2025-03-16T09:50:59.215Z" |
      | 'UPSERT_PRICE_INFO'                 | '2025041500003' | '014'         | '00383'       | 2.95          | 1             | '#notpresent' | '#notpresent' | null          | '#notpresent' | '4.51'            | 'Y'                 | null          | 'TWTR'        | 0             | null          | null          | 1             | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '#notpresent'   | '#notpresent' | '#notpresent'   | '#notpresent'  | '#notpresent'              |
      | 'INSERT_LINKED_OFFER'               | '#notpresent'   | '014'         | '00383'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'     | '#notpresent'       | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'      | '#notpresent'       | '#notpresent' | '2025041500003' | '28250'       | '#notpresent'   | '#notpresent'  | '#notpresent'              |

    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

    #Read and mock the test payload
    * table events
      | event                         | cpurKma | cpurDiv | cpurCoupon      | cpurEffDate                      | cpurExpDate                     | cpurRedPrice1 | cpurRedQty    | cpurCentsOff  | cpurPcntItems | cpurBuyxGet1  | cpurCouponType |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000018374' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '0'           | 1             | '#notpresent' | '60'          | '#notpresent' | 'P'            |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000028250' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '2.5'         | 1             | '#notpresent' | '0'           | '#notpresent' | 'N'            |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000011772' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '64.99'       | 1             | '#notpresent' | '0'           | '#notpresent' | 'N'            |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000018372' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '0'           | 1             | '#notpresent' | '25'          | '#notpresent' | 'P'            |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000016153' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '9.99'        | 1             | '#notpresent' | '0'           | '#notpresent' | 'N'            |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000018373' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '3.99'        | 1             | '#notpresent' | '0'           | '#notpresent' | 'N'            |
      | 'LINKED_OFFER_UPSERT_DETAILS' | '014'   | '014'   | '0010000028250' | parser.getDate("yyy-MM-dd", -15) | parser.getDate("yyy-MM-dd", 30) | '2.5'         | 1             | '#notpresent' | '0'           | '#notpresent' | 'N'            |

    * def loud_payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator', { data: { events: events } }).final_payloads

  @smoke @regression
  Scenario: Validate event type "INSERT_REGULAR" is working as expected
    Given karate.log(payloads_array[0])
    And karate.log(payloads_array[1])

    * def upc = '2024103100000'
    * def division = payloads_array[0].division
    * def store = payloads_array[0].store
    * def effective_date = parser.parseDate(payloads_array[0].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def type = payloads_array[1].emergencyPriceChanges[0].eventType

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[0])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_REGULAR in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[1])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[0].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_REGULAR"}).store_prices_row

    Then match store_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[1].emergencyPriceChanges[0].regularNFor
    And match store_prices_row.epc_regular_price_amt == payloads_array[1].emergencyPriceChanges[0].regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[1].emergencyPriceChanges[0].eventType

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @smoke @regression
  Scenario: Validate event type "INSERT_PROMO" is working as expected
    Given karate.log(payloads_array[2])
    And karate.log(payloads_array[3])
    * def type = payloads_array[3].emergencyPriceChanges[0].eventType

    * def upc = '2024103100001'
    * def division = payloads_array[2].division
    * def store = payloads_array[2].store
    * def effective_date = parser.parseDate(payloads_array[2].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def epc_promo_effective = parser.parseDate(payloads_array[3].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def epc_promo_expiration = payloads_array[3].emergencyPriceChanges[0].promoExpirationDate

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[2])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_PROMO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[3])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[2].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_PROMO"}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == "N"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == payloads_array[3].emergencyPriceChanges[0].linkedOffer
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == 0.0
    And match store_prices_row.epc_promo_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_expirarion_date == epc_promo_expiration
    And match store_prices_row.epc_promo_nfor_cnt == payloads_array[3].emergencyPriceChanges[0].promoNFor
    And match store_prices_row.epc_promo_price_amt == payloads_array[3].emergencyPriceChanges[0].promoPrice
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[2].regularNFor
    And match store_prices_row.epc_regular_price_amt == payloads_array[2].regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[3].emergencyPriceChanges[0].eventType

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @smoke @regression
  Scenario: Validate event type "INSERT_LINKED_OFFER" is working as expected
    Given karate.log(payloads_array[4])
    And karate.log(payloads_array[5])
    * def type = payloads_array[5].emergencyPriceChanges[0].eventType

    * def upc = '2024103100002'
    * def linked_offer_cd = payloads_array[5].emergencyPriceChanges[0].linkedOffer
    * def division = payloads_array[4].division
    * def store = payloads_array[4].store
    * def effective_date = parser.parseDate(payloads_array[4].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    * def linked_offer_cd_13_digits = '00100000' + linked_offer_cd

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd_13_digits})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[4])

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[1])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[5])

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd_13_digits}).linked_offer_details_lkp_row
    * karate.log(linked_offer_details_lkp_row)

    * def lo_reduced_price = linked_offer_details_lkp_row.reduced_price_amt
    * def lo_reduced_qty = linked_offer_details_lkp_row.reduced_qty_cnt
    * def epc_promo_effective = parser.parseDate(payloads_array[5].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def lo_expiration_date = parser.parseDate(linked_offer_details_lkp_row.expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[4].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_LINKED_OFFER"}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == "N"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == 0
    And match store_prices_row.epc_promo_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_expirarion_date == lo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == lo_reduced_qty
    And match store_prices_row.epc_promo_price_amt == lo_reduced_price
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[4].regularNFor
    And match store_prices_row.epc_regular_price_amt == payloads_array[4].regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[5].emergencyPriceChanges[0].eventType

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd_13_digits})


  @smoke @regression
  Scenario: Validate event type "INSERT_CENTSOFF_BY_LINKED_OFFER" is working as expected
    Given karate.log(payloads_array[6])
    And karate.log(payloads_array[7])
    And karate.log(payloads_array[8])
    * def type = payloads_array[8].emergencyPriceChanges[0].eventType

    * def upc = '2024103100003'
    * def division = payloads_array[6].division
    * def store = payloads_array[6].store
    * def effective_date = parser.parseDate(payloads_array[6].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def linked_offer_cd = payloads_array[8].emergencyPriceChanges[0].linkedOffer
    * def epc_promo_effective = parser.parseDate(payloads_array[8].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def payload_cents_off_amt = payloads_array[8].emergencyPriceChanges[0].centsOffAmount
    * def linked_offer_cd_13_digits = '00100000' + payloads_array[7].emergencyPriceChanges[0].linkedOffer

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd_13_digits})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[6])

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[2])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[7])

    #Validate epc applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "INSERT_LINKED_OFFER"})

    #Produce epc's INSERT_CENTSOFF_BY_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[8])

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    * def linked_offer_cd_13_digits = '00100000' + linked_offer_cd
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd_13_digits}).linked_offer_details_lkp_row

    * def lo_expiration_date = parser.parseDate(linked_offer_details_lkp_row.expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def lo_reduced_qty = linked_offer_details_lkp_row.reduced_qty_cnt

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[6].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_CENTSOFF_BY_LINKED_OFFER"}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == 'C'
    And match store_prices_row.cents_off_amt == payloads_array[8].emergencyPriceChanges[0].centsOffAmount
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == 0.0
    And match store_prices_row.epc_promo_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_expirarion_date == lo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == lo_reduced_qty
    And match store_prices_row.epc_promo_price_amt == +(payloads_array[6].regularPrice - payloads_array[8].emergencyPriceChanges[0].centsOffAmount).toFixed(1)
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[6].regularNFor
    And match store_prices_row.epc_regular_price_amt == payloads_array[6].regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[8].emergencyPriceChanges[0].eventType

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd_13_digits})

  @smoke @regression
  Scenario: Validate event type "INSERT_PERCENTOFF_BY_LINKED_OFFER" is working as expected
    Given karate.log(payloads_array[9])
    And karate.log(payloads_array[10])
    And karate.log(payloads_array[11])
    * def type = payloads_array[11].emergencyPriceChanges[0].eventType

    * def upc = '2024103100004'
    * def division = payloads_array[9].division
    * def store = payloads_array[9].store
    * def regular_price = payloads_array[9].regularPrice
    * def effective_date = parser.parseDate(payloads_array[9].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def epc_promo_effective = parser.parseDate(payloads_array[11].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def payload_percent_off_amt = payloads_array[11].emergencyPriceChanges[0].percentOffItems
    * def linked_offer_cd = payloads_array[11].emergencyPriceChanges[0].linkedOffer

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    * def linked_offer_cd_13_digits = '00100000' + linked_offer_cd
    When def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd_13_digits}).linked_offer_details_lkp_row

    * def lo_expiration_date = parser.parseDate(linked_offer_details_lkp_row.expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    * def coupon_type_cd = linked_offer_details_lkp_row.coupon_type_cd
    * def lo_reduced_qty = linked_offer_details_lkp_row.reduced_qty_cnt

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd_13_digits})

    #Produce upsert_price_info in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[9])

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[3])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_LINKED_OFFER in desp
    And  karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[10])

    #Validate epc applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "INSERT_LINKED_OFFER"})

    #Produce epc's INSERT_PERCENTOFF_BY_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[11])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[9].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_PERCENTOFF_BY_LINKED_OFFER"}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == coupon_type_cd
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == 0.0
    And match store_prices_row.epc_promo_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:s.SSS'Z'", "yyyy-MM-dd")
    And match promo_epc_expirarion_date == lo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == lo_reduced_qty
    And match store_prices_row.epc_promo_price_amt == +(regular_price * payload_percent_off_amt ).toFixed(1)
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[9].regularNFor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[11].emergencyPriceChanges[0].eventType

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka message / MAINTENANCE
    #Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd_13_digits})

  @smoke @regression
  Scenario: Validate event type "INSERT_REGULAR_BY_LINKED_OFFER" is working as expected
    Given karate.log(payloads_array[12])
    And karate.log(payloads_array[13])
    And karate.log(payloads_array[14])
    * def type = payloads_array[14].emergencyPriceChanges[0].eventType

    * def upc = '2024103100005'
    * def division = payloads_array[12].division
    * def store = payloads_array[12].store
    * def regular_price = payloads_array[12].regularPrice
    * def effective_date = parser.parseDate(payloads_array[12].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def epc_promo_effective = parser.parseDate(payloads_array[14].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def payload_regular_price = payloads_array[14].emergencyPriceChanges[0].regularPrice
    * def payload_regular_nfor = payloads_array[14].emergencyPriceChanges[0].regularNFor
    * def linked_offer_cd = payloads_array[14].emergencyPriceChanges[0].linkedOffer

    #Get linked offer from 'local_price_linked_offer_details_lkp' table
    * def linked_offer_cd_13_digits = '00100000' + linked_offer_cd
    And def linked_offer_details_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd_13_digits}).linked_offer_details_lkp_row

    * def lo_expiration_date = parser.parseDate(linked_offer_details_lkp_row.expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    * def coupon_type_cd = linked_offer_details_lkp_row.coupon_type_cd
    * def lo_reduced_qty = linked_offer_details_lkp_row.reduced_qty_cnt

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd_13_digits})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[12])

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[4])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[13])

    #Validate epc applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "INSERT_LINKED_OFFER"})

    #Produce epc's INSERT_REGULAR_BY_LINKED_OFFER in desp
    * karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[14])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[12].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_REGULAR_BY_LINKED_OFFER"}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == coupon_type_cd
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    * def promo_epc_effective_date = parser.parseDate(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match promo_epc_effective_date == epc_promo_effective
    And match store_prices_row.epc_promo_equalized_price_amt == 0.0
    And match store_prices_row.epc_promo_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_promo_equalized_price_unit == "PER EACH"
    * def promo_epc_expirarion_date = parser.parseDate(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match promo_epc_expirarion_date == lo_expiration_date
    And match store_prices_row.epc_promo_nfor_cnt == payload_regular_nfor
    And match store_prices_row.epc_promo_price_amt == payload_regular_price
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[12].regularNFor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[14].emergencyPriceChanges[0].eventType

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd_13_digits})

  @smoke @regression
  Scenario: Validate event type "INSERT_REGULAR_WITH_PROMO_DELETE" is working as expected
    Given karate.log(payloads_array[15])
    And karate.log(loud_payloads_array[0])
    And karate.log(payloads_array[16])
    And karate.log(payloads_array[17])
    * def type = payloads_array[17].emergencyPriceChanges[0].eventType

    * def upc = '2024103100006'
    * def division = payloads_array[15].division
    * def store = payloads_array[15].store
    * def effective_date = parser.parseDate(payloads_array[15].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def payload_regular_price = payloads_array[17].emergencyPriceChanges[0].regularPrice
    * def payload_regular_nfor = payloads_array[17].emergencyPriceChanges[0].regularNFor
    * def linked_offer_cd_13_digits = '00100000' + payloads_array[16].emergencyPriceChanges[0].linkedOffer

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd_13_digits})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[15])

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[0])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce EPC's INSERT_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[16])

    #Validate epc applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "INSERT_LINKED_OFFER"})

    #Produce EPC's INSERT_REGULAR_WITH_PROMO_DELETE in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[17])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[15].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_REGULAR_WITH_PROMO_DELETE"}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payload_regular_nfor
    And match store_prices_row.epc_regular_price_amt == payload_regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "null"
    And match store_prices_row.event_type_cd == payloads_array[17].emergencyPriceChanges[0].eventType

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd_13_digits})

  @smoke @regression
  Scenario: Validate event type "DELETE_PROMO" is working as expected
    Given karate.log(payloads_array[18])
    And karate.log(payloads_array[19])
    And karate.log(payloads_array[20])
    * def type = payloads_array[20].emergencyPriceChanges[0].eventType

    * def upc = '2024103100007'
    * def division = payloads_array[18].division
    * def store = payloads_array[18].store
    * def regular_price = payloads_array[18].regularPrice
    * def regular_nfor = payloads_array[18].regularNFor
    * def effective_date = parser.parseDate(payloads_array[18].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def epc_promo_effective = parser.parseDate(payloads_array[20].emergencyPriceChanges[0].timestamp, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    * def linked_offer_cd = payloads_array[20].emergencyPriceChanges[0].linkedOffer
    * def linked_offer_cd_13_digits = '00100000' + payloads_array[19].emergencyPriceChanges[0].linkedOffer

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd_13_digits})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[18])

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[5])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate upsert applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"})

    #Produce epc's INSERT_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[19])

    #Validate epc applied
    And karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "INSERT_LINKED_OFFER"})

    #Produce epc's DELETE_PROMO in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[20])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[18].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "DELETE_PROMO"}).store_prices_row

    Then match store_prices_row.item_id == upc
    And match store_prices_row.coupon_type_cd == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0.0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == regular_nfor
    And match store_prices_row.epc_regular_price_amt == regular_price
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == "null"
    And match store_prices_row.event_type_cd == payloads_array[20].emergencyPriceChanges[0].eventType

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd_13_digits})

  @smoke @regression
  Scenario: Validate event type "INSERT_REGULAR" for a TwoTier Item deletes TwoTier Fields
    Given karate.log(payloads_array[21])
    And karate.log(payloads_array[22])

    * def upc = payloads_array[21].upc
    * def division = payloads_array[21].division
    * def store = payloads_array[21].store
    * def effective_date = parser.parseDate(payloads_array[21].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def type = payloads_array[22].emergencyPriceChanges[0].eventType
    * set payloads_array[21].twoTierEligibleFlag = 'Y'

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[21])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[21].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.display_template_txt == "PriceDrop"
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.reference_price_amt == 4.51
    And match store_prices_row.label_cd == "TWTR"
    And match store_prices_row.two_tier_eligible_flag == "Y"
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"

    #Produce epc's INSERT_REGULAR in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[22])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[21].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_REGULAR"}).store_prices_row

    Then match store_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[22].emergencyPriceChanges[0].regularNFor
    And match store_prices_row.epc_regular_price_amt == payloads_array[22].emergencyPriceChanges[0].regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[22].emergencyPriceChanges[0].eventType
    And match store_prices_row.two_tier_eligible_flag == "null"
    And match store_prices_row.display_template_txt == "PriceDrop"
    And match store_prices_row.reference_nfor_cnt == "null"
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.label_cd == "null"

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @smoke @regression
  Scenario: Validate event type "INSERT_REGULAR_WITH_PROMO_DELETE" for a TwoTier Item deletes TwoTier Fields
    Given karate.log(payloads_array[23])
    And karate.log(payloads_array[24])

    * def upc = payloads_array[23].upc
    * def division = payloads_array[23].division
    * def store = payloads_array[23].store
    * def effective_date = parser.parseDate(payloads_array[23].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def type = payloads_array[24].emergencyPriceChanges[0].eventType
    * set payloads_array[23].twoTierEligibleFlag = 'Y'

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[23])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[23].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.display_template_txt == "PriceDrop"
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.reference_price_amt == 4.51
    And match store_prices_row.label_cd == "TWTR"
    And match store_prices_row.two_tier_eligible_flag == "Y"
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"

    #Produce epc's INSERT_REGULAR in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[24])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[23].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices_w_epc_event', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp, "event": "INSERT_REGULAR_WITH_PROMO_DELETE"}).store_prices_row

    Then match store_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    * def actual_epc_effective_date = parser.parseDate(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_epc_effective_date == effective_date
    And match store_prices_row.epc_regular_equalized_price_amt == 0
    And match store_prices_row.epc_regular_equalized_price_denomination == "CENT"
    And match store_prices_row.epc_regular_equalized_price_unit == "PER EACH"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == payloads_array[24].emergencyPriceChanges[0].regularNFor
    And match store_prices_row.epc_regular_price_amt == payloads_array[24].emergencyPriceChanges[0].regularPrice
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == payloads_array[24].emergencyPriceChanges[0].eventType
    And match store_prices_row.two_tier_eligible_flag == "null"
    And match store_prices_row.display_template_txt == "PriceDrop"
    And match store_prices_row.reference_nfor_cnt == "null"
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.label_cd == "null"

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate event type "INSERT_PROMO" not applied over TwoTier Item
    Given karate.log(payloads_array[25])
    And karate.log(payloads_array[26])

    * def upc = payloads_array[25].upc
    * def division = payloads_array[25].division
    * def store = payloads_array[25].store
    * def effective_date = parser.parseDate(payloads_array[25].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def type_pos = payloads_array[25].eventHeader.type
    * def type = payloads_array[26].emergencyPriceChanges[0].eventType
    * set payloads_array[25].twoTierEligibleFlag = 'Y'

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[25])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[25].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.display_template_txt == "PriceDrop"
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.reference_price_amt == 4.51
    And match store_prices_row.label_cd == "TWTR"
    And match store_prices_row.two_tier_eligible_flag == "Y"
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"

    #Produce epc's INSERT_REGULAR in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[26])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[25].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "null"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.reference_price_amt == 4.51
    And match store_prices_row.label_cd == "TWTR"
    And match store_prices_row.two_tier_eligible_flag == "Y"
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type_pos]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type_pos})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})

  @regression
  Scenario: Validate event type "INSERT_LINKED_OFFER" not applied over TwoTier Item
    Given karate.log(payloads_array[27])
    And karate.log(payloads_array[28])

    * def upc = payloads_array[27].upc
    * def division = payloads_array[27].division
    * def store = payloads_array[27].store
    * def effective_date = parser.parseDate(payloads_array[27].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def type_pos = payloads_array[27].eventHeader.type
    * def type = payloads_array[28].emergencyPriceChanges[0].eventType
    * set payloads_array[27].twoTierEligibleFlag = 'Y'
    * def linked_offer_cd_13_digits = '00100000' + payloads_array[28].emergencyPriceChanges[0].linkedOffer

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd_13_digits})

    #Produce upsert_price_info in desp
    When karate.call('classpath:/com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', payloads_array[27])

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', loud_payloads_array[6])

    #Get facility id
    And def facility_id = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[27].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.display_template_txt == "PriceDrop"
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.reference_price_amt == 4.51
    And match store_prices_row.label_cd == "TWTR"
    And match store_prices_row.two_tier_eligible_flag == "Y"
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"

    #Produce epc's INSERT_LINKED_OFFER in desp
    And karate.call('classpath:/com/krogerqa/oneppc/nonposh/epc/features/epc.feature', payloads_array[28])

    #Validate store_prices record in table
    * def effective_date_tmp = parser.parseDate(payloads_array[27].effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC") + "T00:00:00Z"
    And def store_prices_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_store_prices', {"facility_id": facility_id, "item_id": upc, "effective_date": effective_date_tmp}).store_prices_row

    Then match store_prices_row.item_id == upc
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_display_template_txt == "null"
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.reference_price_amt == 4.51
    And match store_prices_row.label_cd == "TWTR"
    And match store_prices_row.two_tier_eligible_flag == "Y"
    And match store_prices_row.event_type_cd == "STORE_PRICE_UPDATE_EVENT"

    #Get Desp Kafka message
    And json message = karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@get_message', {arg: [upc, division, store, type_pos]}).message

    #Validate DESP Kafka nmessage
    Then karate.call('classpath:com/krogerqa/oneppc/common/desp-consumer.feature@validate_upsert_price_info', {"desp_message": message, "store_prices_row": store_prices_row, "division": division, "store": store, "type": type_pos})

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', {"upc": upc, "division": division, "store": store})
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division, "cpurDiv": division, "cpurCoupon": linked_offer_cd_13_digits})
