Feature: Linked Offer (Azure) Positive test cases
  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

    #Read and mock the test payload
    * table events
      | event                               | cpurKma         | cpurDiv       | cpurCoupon      | cpurEffDate   | cpurExpDate   | cpurRedPrice1 | cpurRedQty    | cpurCentsOff    | cpurPcntItems     | cpurBuyxGet1  | cpurCouponType |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '#notpresent'   |  null         | '2025022400000' |'#notpresent'  | '#notpresent' | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'  |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '#notpresent'   | '#notpresent' | '2025022400001' |'#notpresent'  | '#notpresent' | '0'           | '#notpresent' | '#notpresent'   | '#notpresent'     | 1             | 'B'            |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '#notpresent'   | '#notpresent' | '2025022400002' |'#notpresent'  | '#notpresent' | '0'           | '#notpresent' | '0.50'          | '#notpresent'     | '#notpresent' | 'C'            |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '#notpresent'   | '#notpresent' | '2025022400003' |'#notpresent'  | '#notpresent' | '0'           | '#notpresent' | '#notpresent'   | '15'              | '#notpresent' | 'P'            |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '#notpresent'   | '#notpresent' | '2025022400004' |"2024-10-25"   | '#notpresent' | '0'           | '#notpresent' | '#notpresent'   | '#notpresent'     | 1             | 'B'            |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '#notpresent'   | '#notpresent' | '2025022400005' |"2026-01-25"   | "2026-02-25"  | '0'           | '#notpresent' | '0.70'          | '#notpresent'     | '#notpresent' | 'C'            |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '#notpresent'   | '#notpresent' | '2025022400006' |"2024-01-25"   | "2024-02-25"  | '0'           | '#notpresent' | '#notpresent'   | '10'              | '#notpresent' | 'P'            |
      | 'LINKED_OFFER_UPSERT_DETAILS'       | '#notpresent'   | '#notpresent' | '2025022400007' |"2024-01-25"   | "2026-02-25"  | '#notpresent' | '#notpresent' | '#notpresent'   | '#notpresent'     | '#notpresent' | '#notpresent'  |

    * def payloads_array = karate.call('classpath:com/krogerqa/oneppc/common/payload-generator.feature@test_data_generator.feature', { data: { events: events } }).final_payloads

  #----------------------------------------------------Scenario 1----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @smoke @regression
  Scenario: Create Net Value promotion by 'LINKED_OFFER_DELETE_DETAILS' event

    * def linked_offer_cd = '2025022400000'
    * def division_id = payloads_array[0].cpurKma
    * def effective_date = parser.parseDate(payloads_array[0].cpurEffDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    Given karate.log(payloads_array[0])

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[0])

    #Validate record was successfully inserted into one_ppc_local_price_linked_offer_details_lkp table
    * def effective_ts_tmp = parser.parseDate(payloads_array[0].cpurEffDate, "yyyy-MM-dd","yyyy-MM-dd'T'04:00:00'Z'")
    And def linked_offer_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp_by_effective_ts', {"division": division_id, "linked_offer_cd": linked_offer_cd, "effective_ts": effective_ts_tmp}).linked_offer_details_lkp_row

    Then match linked_offer_lkp_row.division_id == division_id
    And match linked_offer_lkp_row.linked_offer_cd == linked_offer_cd
    And match linked_offer_lkp_row.buy_qty == payloads_array[0].cpurBuyxGet1
    And match linked_offer_lkp_row.cents_off_amt == +payloads_array[0].cpurCentsOff
    And match linked_offer_lkp_row.coupon_type_cd == payloads_array[0].cpurCouponType
    And match linked_offer_lkp_row.effective_ts == effective_ts_tmp
    * def actual_expiration_ts = parser.parseDate(payloads_array[0].cpurExpDate, "yyyy-MM-dd","yyyy-MM-dd'T'05:00:00'Z'")
    And match linked_offer_lkp_row.expiration_ts == actual_expiration_ts
    And match linked_offer_lkp_row.get_qty == 1
    * def actual_modified_ts = parser.parseDate(linked_offer_lkp_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_lkp_row.pct_off_vlu == +payloads_array[0].cpurPcntItems
    And match linked_offer_lkp_row.reduced_price_amt == +payloads_array[0].cpurRedPrice1
    And match linked_offer_lkp_row.reduced_qty_cnt == +payloads_array[0].cpurRedQty

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})
    And def linked_offer_lkp_row_count = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_count_local_price_linked_offer_details_lkp', {"division": division_id, "linked_offer_cd": linked_offer_cd}).count
    And match linked_offer_lkp_row_count == 0

  #----------------------------------------------------Scenario 2----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @smoke @regression
  Scenario: Create BOGO promotion by 'LINKED_OFFER_DELETE_DETAILS' event

    * def linked_offer_cd = '2025022400001'
    * def division_id = payloads_array[1].cpurKma
    * def effective_date = parser.parseDate(payloads_array[1].cpurEffDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    Given karate.log(payloads_array[1])

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[1])

    #Validate record was successfully inserted into one_ppc_local_price_linked_offer_details_lkp table
    * def effective_ts_tmp = parser.parseDate(payloads_array[1].cpurEffDate, "yyyy-MM-dd","yyyy-MM-dd'T'04:00:00'Z'")
    And def linked_offer_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp_by_effective_ts', {"division": division_id, "linked_offer_cd": linked_offer_cd, "effective_ts": effective_ts_tmp}).linked_offer_details_lkp_row

    Then match linked_offer_lkp_row.division_id == division_id
    And match linked_offer_lkp_row.linked_offer_cd == linked_offer_cd
    And match linked_offer_lkp_row.buy_qty == payloads_array[1].cpurBuyxGet1
    And match linked_offer_lkp_row.cents_off_amt == +payloads_array[1].cpurCentsOff
    And match linked_offer_lkp_row.coupon_type_cd == payloads_array[1].cpurCouponType
    And match linked_offer_lkp_row.effective_ts == effective_ts_tmp
    * def actual_expiration_ts = parser.parseDate(payloads_array[1].cpurExpDate, "yyyy-MM-dd","yyyy-MM-dd'T'05:00:00'Z'")
    And match linked_offer_lkp_row.expiration_ts == actual_expiration_ts
    And match linked_offer_lkp_row.get_qty == 1
    * def actual_modified_ts = parser.parseDate(linked_offer_lkp_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_lkp_row.pct_off_vlu == +payloads_array[1].cpurPcntItems
    And match linked_offer_lkp_row.reduced_price_amt == +payloads_array[1].cpurRedPrice1
    And match linked_offer_lkp_row.reduced_qty_cnt == +payloads_array[1].cpurRedQty

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})

  #----------------------------------------------------Scenario 3----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @smoke @regression
  Scenario: Create Cents Off promotion by 'LINKED_OFFER_DELETE_DETAILS' event

    * def linked_offer_cd = '2025022400002'
    * def division_id = payloads_array[2].cpurKma
    * def effective_date = parser.parseDate(payloads_array[2].cpurEffDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    Given karate.log(payloads_array[2])

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[2])

    #Validate record was successfully inserted into one_ppc_local_price_linked_offer_details_lkp table
    * def effective_ts_tmp = parser.parseDate(payloads_array[2].cpurEffDate, "yyyy-MM-dd","yyyy-MM-dd'T'04:00:00'Z'")
    And def linked_offer_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp_by_effective_ts', {"division": division_id, "linked_offer_cd": linked_offer_cd, "effective_ts": effective_ts_tmp}).linked_offer_details_lkp_row

    Then match linked_offer_lkp_row.division_id == division_id
    And match linked_offer_lkp_row.linked_offer_cd == linked_offer_cd
    And match linked_offer_lkp_row.buy_qty == payloads_array[2].cpurBuyxGet1
    And match linked_offer_lkp_row.cents_off_amt == +payloads_array[2].cpurCentsOff
    And match linked_offer_lkp_row.coupon_type_cd == payloads_array[2].cpurCouponType
    And match linked_offer_lkp_row.effective_ts == effective_ts_tmp
    * def actual_expiration_ts = parser.parseDate(payloads_array[2].cpurExpDate, "yyyy-MM-dd","yyyy-MM-dd'T'05:00:00'Z'")
    And match linked_offer_lkp_row.expiration_ts == actual_expiration_ts
    And match linked_offer_lkp_row.get_qty == 1
    * def actual_modified_ts = parser.parseDate(linked_offer_lkp_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_lkp_row.pct_off_vlu == +payloads_array[2].cpurPcntItems
    And match linked_offer_lkp_row.reduced_price_amt == +payloads_array[2].cpurRedPrice1
    And match linked_offer_lkp_row.reduced_qty_cnt == +payloads_array[2].cpurRedQty

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})

  #----------------------------------------------------Scenario 4----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @smoke @regression
  Scenario: Create Percent Off promotion by 'LINKED_OFFER_DELETE_DETAILS' event

    * def linked_offer_cd = '2025022400003'
    * def division_id = payloads_array[3].cpurKma
    * def effective_date = parser.parseDate(payloads_array[3].cpurEffDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    Given karate.log(payloads_array[3])

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[3])

    #Validate record was successfully inserted into one_ppc_local_price_linked_offer_details_lkp table
    * def effective_ts_tmp = parser.parseDate(payloads_array[3].cpurEffDate, "yyyy-MM-dd","yyyy-MM-dd'T'04:00:00'Z'")
    And def linked_offer_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp_by_effective_ts', {"division": division_id, "linked_offer_cd": linked_offer_cd, "effective_ts": effective_ts_tmp}).linked_offer_details_lkp_row

    Then match linked_offer_lkp_row.division_id == division_id
    And match linked_offer_lkp_row.linked_offer_cd == linked_offer_cd
    And match linked_offer_lkp_row.buy_qty == payloads_array[3].cpurBuyxGet1
    And match linked_offer_lkp_row.cents_off_amt == +payloads_array[3].cpurCentsOff
    And match linked_offer_lkp_row.coupon_type_cd == payloads_array[3].cpurCouponType
    And match linked_offer_lkp_row.effective_ts == effective_ts_tmp
    * def actual_expiration_ts = parser.parseDate(payloads_array[3].cpurExpDate, "yyyy-MM-dd","yyyy-MM-dd'T'05:00:00'Z'")
    And match linked_offer_lkp_row.expiration_ts == actual_expiration_ts
    And match linked_offer_lkp_row.get_qty == 1
    * def actual_modified_ts = parser.parseDate(linked_offer_lkp_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_lkp_row.pct_off_vlu == +payloads_array[3].cpurPcntItems
    And match linked_offer_lkp_row.reduced_price_amt == +payloads_array[3].cpurRedPrice1
    And match linked_offer_lkp_row.reduced_qty_cnt == +payloads_array[3].cpurRedQty

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})

  #----------------------------------------------------Scenario 5----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @regression
  Scenario: LOD with Effective date in the past

    * def linked_offer_cd = '2025022400004'
    * def division_id = payloads_array[4].cpurKma
    * def effective_date = parser.parseDate(payloads_array[4].cpurEffDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    Given karate.log(payloads_array[4])

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[4])

    #Validate record was successfully inserted into one_ppc_local_price_linked_offer_details_lkp table
    * def effective_ts_tmp = parser.parseDate(payloads_array[4].cpurEffDate, "yyyy-MM-dd","yyyy-MM-dd'T'04:00:00'Z'")
    And def linked_offer_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp_by_effective_ts', {"division": division_id, "linked_offer_cd": linked_offer_cd, "effective_ts": effective_ts_tmp}).linked_offer_details_lkp_row

    Then match linked_offer_lkp_row.division_id == division_id
    And match linked_offer_lkp_row.linked_offer_cd == linked_offer_cd
    And match linked_offer_lkp_row.buy_qty == payloads_array[4].cpurBuyxGet1
    And match linked_offer_lkp_row.cents_off_amt == +payloads_array[4].cpurCentsOff
    And match linked_offer_lkp_row.coupon_type_cd == payloads_array[4].cpurCouponType
    And match linked_offer_lkp_row.effective_ts == effective_ts_tmp
    * def actual_expiration_ts = parser.parseDate(payloads_array[4].cpurExpDate, "yyyy-MM-dd","yyyy-MM-dd'T'05:00:00'Z'")
    And match linked_offer_lkp_row.expiration_ts == actual_expiration_ts
    And match linked_offer_lkp_row.get_qty == 1
    * def actual_modified_ts = parser.parseDate(linked_offer_lkp_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_lkp_row.pct_off_vlu == +payloads_array[4].cpurPcntItems
    And match linked_offer_lkp_row.reduced_price_amt == +payloads_array[4].cpurRedPrice1
    And match linked_offer_lkp_row.reduced_qty_cnt == +payloads_array[4].cpurRedQty

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})

  #----------------------------------------------------Scenario 6----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @regression
  Scenario: LOD with Effective date and Expiration date in the future

    * def linked_offer_cd = '2025022400005'
    * def division_id = payloads_array[5].cpurKma
    * def effective_date = parser.parseDate(payloads_array[5].cpurEffDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    Given karate.log(payloads_array[5])

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[5])

    #Validate record was successfully inserted into one_ppc_local_price_linked_offer_details_lkp table
    * def effective_ts_tmp = parser.parseDate(payloads_array[5].cpurEffDate, "yyyy-MM-dd", "yyyy-MM-dd'T'05:00:00'Z'")
    And def linked_offer_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp_by_effective_ts', {"division": division_id, "linked_offer_cd": linked_offer_cd, "effective_ts": effective_ts_tmp}).linked_offer_details_lkp_row

    Then match linked_offer_lkp_row.division_id == division_id
    And match linked_offer_lkp_row.linked_offer_cd == linked_offer_cd
    And match linked_offer_lkp_row.buy_qty == payloads_array[5].cpurBuyxGet1
    And match linked_offer_lkp_row.cents_off_amt == +payloads_array[5].cpurCentsOff
    And match linked_offer_lkp_row.coupon_type_cd == payloads_array[5].cpurCouponType
    And match linked_offer_lkp_row.effective_ts == effective_ts_tmp
    * def actual_expiration_ts = parser.parseDate(payloads_array[5].cpurExpDate, "yyyy-MM-dd", "yyyy-MM-dd'T'05:00:00'Z'")
    And match linked_offer_lkp_row.expiration_ts == actual_expiration_ts
    And match linked_offer_lkp_row.get_qty == 1
    * def actual_modified_ts = parser.parseDate(linked_offer_lkp_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_lkp_row.pct_off_vlu == +payloads_array[5].cpurPcntItems
    And match linked_offer_lkp_row.reduced_price_amt == +payloads_array[5].cpurRedPrice1
    And match linked_offer_lkp_row.reduced_qty_cnt == +payloads_array[5].cpurRedQty

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})

  #----------------------------------------------------Scenario 7----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @regression
  Scenario: LOD with Effective date and Expiration date in the past

    * def linked_offer_cd = '2025022400006'
    * def division_id = payloads_array[6].cpurKma
    * def effective_date = parser.parseDate(payloads_array[6].cpurEffDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    Given karate.log(payloads_array[6])

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[6])

    #Validate record was successfully inserted into one_ppc_local_price_linked_offer_details_lkp table
    * def effective_ts_tmp = parser.parseDate(payloads_array[6].cpurEffDate, "yyyy-MM-dd", "yyyy-MM-dd'T'05:00:00'Z'")
    And def linked_offer_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp_by_effective_ts', {"division": division_id, "linked_offer_cd": linked_offer_cd, "effective_ts": effective_ts_tmp}).linked_offer_details_lkp_row

    Then match linked_offer_lkp_row.division_id == division_id
    And match linked_offer_lkp_row.linked_offer_cd == linked_offer_cd
    And match linked_offer_lkp_row.buy_qty == payloads_array[6].cpurBuyxGet1
    And match linked_offer_lkp_row.cents_off_amt == +payloads_array[6].cpurCentsOff
    And match linked_offer_lkp_row.coupon_type_cd == payloads_array[6].cpurCouponType
    And match linked_offer_lkp_row.effective_ts == effective_ts_tmp
    * def actual_expiration_ts = parser.parseDate(payloads_array[6].cpurExpDate, "yyyy-MM-dd","yyyy-MM-dd'T'05:00:00'Z'")
    And match linked_offer_lkp_row.expiration_ts == actual_expiration_ts
    And match linked_offer_lkp_row.get_qty == 1
    * def actual_modified_ts = parser.parseDate(linked_offer_lkp_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_lkp_row.pct_off_vlu == +payloads_array[6].cpurPcntItems
    And match linked_offer_lkp_row.reduced_price_amt == +payloads_array[6].cpurRedPrice1
    And match linked_offer_lkp_row.reduced_qty_cnt == +payloads_array[6].cpurRedQty

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})

  #----------------------------------------------------Scenario 8----------------------------------------------------
  #------------------------------------------------------------------------------------------------------------------
  @regression
  Scenario: LOD with Effective date in the past and Expiration date in the future.

    * def linked_offer_cd = '2025022400007'
    * def division_id = payloads_array[7].cpurKma
    * def effective_date = parser.parseDate(payloads_array[7].cpurEffDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    Given karate.log(payloads_array[7])

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})

    #Produce LINKED_OFFER_UPSERT_DETAILS event in desp
    And karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', payloads_array[7])

    #Validate record was successfully inserted into one_ppc_local_price_linked_offer_details_lkp table
    * def effective_ts_tmp = parser.parseDate(payloads_array[7].cpurEffDate, "yyyy-MM-dd", "yyyy-MM-dd'T'05:00:00'Z'")
    And def linked_offer_lkp_row = karate.call('classpath:/com/krogerqa/oneppc/common/cassandra-db.feature@select_local_price_linked_offer_details_lkp_by_effective_ts', {"division": division_id, "linked_offer_cd": linked_offer_cd, "effective_ts": effective_ts_tmp}).linked_offer_details_lkp_row

    Then match linked_offer_lkp_row.division_id == division_id
    And match linked_offer_lkp_row.linked_offer_cd == linked_offer_cd
    And match linked_offer_lkp_row.buy_qty == payloads_array[7].cpurBuyxGet1
    And match linked_offer_lkp_row.cents_off_amt == +payloads_array[7].cpurCentsOff
    And match linked_offer_lkp_row.coupon_type_cd == payloads_array[7].cpurCouponType
    And match linked_offer_lkp_row.effective_ts == effective_ts_tmp
    * def actual_expiration_ts = parser.parseDate(payloads_array[7].cpurExpDate, "yyyy-MM-dd","yyyy-MM-dd'T'05:00:00'Z'")
    And match linked_offer_lkp_row.expiration_ts == actual_expiration_ts
    And match linked_offer_lkp_row.get_qty == 1
    * def actual_modified_ts = parser.parseDate(linked_offer_lkp_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match linked_offer_lkp_row.pct_off_vlu == +payloads_array[7].cpurPcntItems
    And match linked_offer_lkp_row.reduced_price_amt == +payloads_array[7].cpurRedPrice1
    And match linked_offer_lkp_row.reduced_qty_cnt == +payloads_array[7].cpurRedQty

    #Cleaning out the existing data with LinkedOfferDetailsDeleteEvent in desp
    * karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {"cpurKma": division_id, "cpurDiv": division_id, "cpurCoupon": linked_offer_cd})

