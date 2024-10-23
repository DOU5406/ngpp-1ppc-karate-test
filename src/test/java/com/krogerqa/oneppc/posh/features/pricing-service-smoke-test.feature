Feature: Pricing Service (Azure) Automated smoke test suite
  Background:
    * configure ssl = true
    * def cassandra_utility = Java.type('com.krogerqa.oneppc.utils.CassandraUtility')
    * def cassandra_session = cassandra_utility.getCassandraSession( cassandra_db_host, 9042, cassandra_db_name,  cassandra_db_user,  cassandra_db_password )
    * def Json_Assert = Java.type('com.krogerqa.karatecentral.utilities.jsonXAssert')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')


  @smoke @regression
  Scenario Outline: Validate Pricing service returns the correct information from a POSH regular price for the following properties "Price", "regularNFor", "orderBy", "sellBy".
    #Read and mock the test payload
    * def upc = "0019235703709"
    * def new_price = 22.95
    * def reg_expected_description = '$' + new_price.toString()
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = upc
    * set upsert_price_info_payload.labelCode = 'R018'
    * set upsert_price_info_payload.regularPrice = new_price
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.referenceNFor = 5

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy from one_ppc_item_attributes table
    * def orderBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def orderBy_item_attributes_row = get[0] orderBy_item_attributes_list[0:]
    * def orderBy = orderBy_item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)

    #Get sellBy from one_ppc_item_attributes table
    * def sellBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def sellBy_item_attributes_row = get[0] sellBy_item_attributes_list[0:]
    * def sellBy = sellBy_item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-01-10T00:00:00Z')]
    * print store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "R018"
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == "null"
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == "null"
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == new_price
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.reference_nfor_cnt == 5
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Read and mock the test payload fro Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service_payload.json')
    * set pricing_service_payload.filter.itemIds[0] = upc
    * set pricing_service_payload.filter.division = division
    * set pricing_service_payload.filter.store = store

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:com/krogerqa/oneppc/posh/features/pricing-service-call.feature') pricing_service_payload
    * def pricingServiceResponse = pricingServiceCall.response

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    #And match pricingServiceResponse[0].store.fsaFlg == "<fsa_flg>"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "<type-of-event>"
    And match pricingServiceResponse[0].store.referenceNFor == 5
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.defaultDescription == reg_expected_description
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price


    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def delete_store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def delete_store_prices_row = get[0] delete_store_prices_list[0:]
    And match delete_store_prices_row.count == 0

    Examples:
      | api-event-call                        | type-of-event                   | fsa_flg |
      | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       |
      | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       |
      | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    |

  @smoke @regression
  Scenario Outline: Validate Pricing service returns the correct information from a POSH price with promo for the following properties "Price", "regularNFor", "orderBy", "sellBy".
    #Read and mock the test payload
    * def upc = "0019235703710"
    * def new_price = 9.99
    * def reg_expected_description = '$' + new_price.toString()
    * def promoPrice = 15.50
    * def promoNFor = 2
    * def expected_default_description =  promoNFor.toString() + ' for $' + promoPrice.toString() + "0"
    * def promo_expected_description =  promoNFor.toString() + '/$' + promoPrice.toString() + "0"
    * def promoEffective = "10/22/2024"
    * def promoExpiration = "01/22/2025"
    * def maxCpn = 99
    * def cpnNo = "987654322"

    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = upc
    * set upsert_price_info_payload.regularPrice = new_price
    * set upsert_price_info_payload.promoPrice = promoPrice
    * set upsert_price_info_payload.promoNFor = promoNFor
    * set upsert_price_info_payload.promoEffectiveDate = promoEffective
    * set upsert_price_info_payload.promoExpirationDate = promoExpiration
    * set upsert_price_info_payload.maxCpnQty = maxCpn
    * set upsert_price_info_payload.cpnNo = cpnNo
    * set upsert_price_info_payload.untFtrAm = 1
    * set upsert_price_info_payload.untPrcSizeCd = "Y"
    * set upsert_price_info_payload.untOvdCd = "Y"
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy from one_ppc_item_attributes table
    * def orderBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def orderBy_item_attributes_row = get[0] orderBy_item_attributes_list[0:]
    * def orderBy = orderBy_item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)

    #Get sellBy from one_ppc_item_attributes table
    * def sellBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def sellBy_item_attributes_row = get[0] sellBy_item_attributes_list[0:]
    * def sellBy = sellBy_item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-01-10T00:00:00Z')]
    * print store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "R014"
    And match store_prices_row.linked_offer_cd == cpnNo
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == (promoPrice/promoNFor)
    And match store_prices_row.promo_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.promo_equalized_price_unit == "PER PAIR"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == promoNFor
    And match store_prices_row.promo_price_amt == promoPrice
    And match store_prices_row.promo_quantity_limit_vlu == maxCpn
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == new_price
    And match store_prices_row.regular_equalized_price_denomination == "DOLLAR"
    And match store_prices_row.regular_equalized_price_unit == "PER PAIR"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == new_price
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt == 1
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "Y"
    And match store_prices_row.unit_size_cd == "Y"
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Read and mock the test payload fro Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service_payload.json')
    * set pricing_service_payload.filter.itemIds[0] = upc
    * set pricing_service_payload.filter.division = division
    * set pricing_service_payload.filter.store = store

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:com/krogerqa/oneppc/posh/features/pricing-service-call.feature') pricing_service_payload
    * def pricingServiceResponse = pricingServiceCall.response

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    #And match pricingServiceResponse[0].store.fsaFlg == "<fsa_flg>"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "<type-of-event>"
    And match pricingServiceResponse[0].store.referenceNFor == 1
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.defaultDescription == reg_expected_description
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.unit == "PER PAIR"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.denomination == "DOLLAR"
    And match pricingServiceResponse[0].store.regular.equivalizedPriceUnit.amount == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.promo.unitPrice  == (promoPrice/promoNFor)
    And match pricingServiceResponse[0].store.promo.defaultDescription == expected_default_description
    And match pricingServiceResponse[0].store.promo.defaultPromoDescription == promo_expected_description
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.quantityLimit  == maxCpn
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.unit  == "PER PAIR"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.denomination  == "DOLLAR"
    And match pricingServiceResponse[0].store.promo.equivalizedPriceUnit.amount  == (promoPrice/promoNFor)
    And match pricingServiceResponse[0].store.promo.nFor.count  == promoNFor
    And match pricingServiceResponse[0].store.promo.nFor.price  == promoPrice
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == cpnNo



    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def delete_store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def delete_store_prices_row = get[0] delete_store_prices_list[0:]
    And match delete_store_prices_row.count == 0

    Examples:
    | api-event-call                        | type-of-event                   | fsa_flg |
    | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       |
    | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       |
    | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    |

  @smoke @regression
  Scenario Outline: Validate Pricing service returns all active and future prices if we send "true" in the "giveAllPrices" property.
    * def upc = "0019235703711"
    * def new_price = 7.50
    * def promoPrice = 6.50
    * def promoNFor = 1
    * def promoEffective = "10/22/2024"
    * def promoExpiration = "01/22/2025"
    * def maxCpn = 99
    * def cpnNo = "987654323"

    * def secondPrice = 8.50
    * def secondPromoPrice = 16
    * def secondPromoNFor = 2
    * def secondPromoEffective = "01/23/2025"
    * def secondPromoExpiration = "02/22/2025"
    * def secondMaxCpn = 15
    * def secondCpnNo = "202410221"
    * def secondRegEffectiveDate = "01/10/2025"

    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = upc
    * set upsert_price_info_payload.regularPrice = new_price
    * set upsert_price_info_payload.promoPrice = promoPrice
    * set upsert_price_info_payload.promoNFor = promoNFor
    * set upsert_price_info_payload.promoEffectiveDate = promoEffective
    * set upsert_price_info_payload.promoExpirationDate = promoExpiration
    * set upsert_price_info_payload.maxCpnQty = maxCpn
    * set upsert_price_info_payload.cpnNo = cpnNo
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy from one_ppc_item_attributes table
    * def orderBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def orderBy_item_attributes_row = get[0] orderBy_item_attributes_list[0:]
    * def orderBy = orderBy_item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)

    #Get sellBy from one_ppc_item_attributes table
    * def sellBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def sellBy_item_attributes_row = get[0] sellBy_item_attributes_list[0:]
    * def sellBy = sellBy_item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-01-10T00:00:00Z')]
    * print store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "R014"
    And match store_prices_row.linked_offer_cd == cpnNo
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == promoNFor
    And match store_prices_row.promo_price_amt == promoPrice
    And match store_prices_row.promo_quantity_limit_vlu == maxCpn
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == new_price
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    # Setting up the SECOND test-payload

    * def second_upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set second_upsert_price_info_payload.upc = upc
    * set second_upsert_price_info_payload.effDate = secondRegEffectiveDate
    * set second_upsert_price_info_payload.regularPrice = secondPrice
    * set second_upsert_price_info_payload.promoPrice = secondPromoPrice
    * set second_upsert_price_info_payload.promoNFor = secondPromoNFor
    * set second_upsert_price_info_payload.promoEffectiveDate = secondPromoEffective
    * set second_upsert_price_info_payload.promoExpirationDate = secondPromoExpiration
    * set second_upsert_price_info_payload.maxCpnQty = secondMaxCpn
    * set second_upsert_price_info_payload.cpnNo = secondCpnNo
    * set second_upsert_price_info_payload.untFtrAm = 0
    * set second_upsert_price_info_payload.untPrcSizeCd = null
    * set second_upsert_price_info_payload.untOvdCd = null
    * set second_upsert_price_info_payload.easCd = null


    * def second_effective_date = parser.parseDate(second_upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def second_promo_effective_date = parser.parseDate(second_upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def second_expiration_date = parser.parseDate(second_upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")


    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', second_upsert_price_info_payload)

    #Validate store_prices record from the SECOND PRICE in table is correct
    * def second_store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def second_store_prices_row = get[0] second_store_prices_list[?(@.effective_date == '2025-01-10T00:00:00Z')]
    * print second_store_prices_row
    Then match second_store_prices_row.item_id == upc
    * def second_actual_effective_date = parser.parseDate(second_store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match second_actual_effective_date == second_effective_date
    And match second_store_prices_row.average_weight_per_unit_vlu == "null"
    And match second_store_prices_row.buy_qty == "null"
    And match second_store_prices_row.calculated_promo_unit_price_amt == "null"
    And match second_store_prices_row.calculated_regular_unit_price_amt == "null"
    And match second_store_prices_row.coupon_type_cd == ""
    And match second_store_prices_row.default_promo_desc == "null"
    And match second_store_prices_row.display_template_txt == "WhiteTag"
    And match second_store_prices_row.e_vic_flag == "null"
    And match second_store_prices_row.electronic_article_surveillance_cd == "null"
    And match second_store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match second_store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match second_store_prices_row.epc_default_promo_desc == "null"
    And match second_store_prices_row.epc_display_template_txt == "null"
    And match second_store_prices_row.epc_linked_offer_cd == "null"
    And match second_store_prices_row.epc_loyalty_flg == "null"
    And match second_store_prices_row.epc_promo_default_description == "null"
    And match second_store_prices_row.epc_promo_effective_ts == "null"
    And match second_store_prices_row.epc_promo_equalized_price_amt == "null"
    And match second_store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match second_store_prices_row.epc_promo_equalized_price_unit == "null"
    And match second_store_prices_row.epc_promo_expiration_ts == "null"
    And match second_store_prices_row.epc_promo_nfor_cnt == "null"
    And match second_store_prices_row.epc_promo_price_amt == "null"
    And match second_store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match second_store_prices_row.epc_promo_secondary_description == "null"
    And match second_store_prices_row.epc_regular_default_description == "null"
    And match second_store_prices_row.epc_regular_effective_ts == "null"
    And match second_store_prices_row.epc_regular_equalized_price_amt == "null"
    And match second_store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match second_store_prices_row.epc_regular_equalized_price_unit == "null"
    And match second_store_prices_row.epc_regular_expiration_ts == "null"
    And match second_store_prices_row.epc_regular_nfor_cnt == "null"
    And match second_store_prices_row.epc_regular_price_amt == "null"
    And match second_store_prices_row.epc_regular_secondary_description == "null"
    And match second_store_prices_row.epc_type_txt == ""
    And match second_store_prices_row.event_type_cd == "<type-of-event>"
    And match second_store_prices_row.fee_links_cd == "0000"
    And match second_store_prices_row.fsa_flg == "<fsa_flg>"
    And match second_store_prices_row.get_qty == "null"
    And match second_store_prices_row.health_saving_account_flg == "null"
    And match second_store_prices_row.label_cd == "R014"
    And match second_store_prices_row.linked_offer_cd == secondCpnNo
    And match second_store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(second_store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match second_store_prices_row.order_by_dsc == "null"
    And match second_store_prices_row.pct_off_vlu == 0
    And match second_store_prices_row.price_required_flg == "N"
    And match second_store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(second_store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == second_promo_effective_date
    And match second_store_prices_row.promo_equalized_price_amt == "null"
    And match second_store_prices_row.promo_equalized_price_denomination == "null"
    And match second_store_prices_row.promo_equalized_price_unit == "null"
    And match second_store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(second_store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == second_expiration_date
    And match second_store_prices_row.promo_nfor_cnt == secondPromoNFor
    And match second_store_prices_row.promo_price_amt == secondPromoPrice
    And match second_store_prices_row.promo_quantity_limit_vlu == secondMaxCpn
    And match second_store_prices_row.promo_secondary_description == "null"
    And match second_store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(second_store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match second_store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match second_store_prices_row.recall_flg == "null"
    And match second_store_prices_row.reduced_price_amt == 0
    And match second_store_prices_row.reduced_qty_cnt == 0
    And match second_store_prices_row.reference_price_amt == "null"
    And match second_store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(second_store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == second_effective_date
    And match second_store_prices_row.regular_equalized_price_amt == "null"
    And match second_store_prices_row.regular_equalized_price_denomination == "null"
    And match second_store_prices_row.regular_equalized_price_unit == "null"
    And match second_store_prices_row.regular_equivalized_unit_price == "null"
    And match second_store_prices_row.regular_expiration_ts == "null"
    And match second_store_prices_row.regular_nfor_cnt == 1
    And match second_store_prices_row.regular_price_amt == secondPrice
    And match second_store_prices_row.regular_secondary_description == "null"
    And match second_store_prices_row.restricted_sale_item_cd == "00"
    And match second_store_prices_row.sell_by_dsc == "null"
    And match second_store_prices_row.source_cd == "merchandising-price"
    And match second_store_prices_row.tare_weight_cd == "0"
    And match second_store_prices_row.unit_factor_amt == 0
    And match second_store_prices_row.unit_of_measure == "null"
    And match second_store_prices_row.unit_per_cd == "null"
    And match second_store_prices_row.unit_size_cd == "null"
    And match second_store_prices_row.reference_nfor_cnt == 1
    And match second_store_prices_row.upc_type == "BASE"
    And match second_store_prices_row.weight_promo_price_required_flg == "null"
    And match second_store_prices_row.weight_regular_price_required_flg == "null"
    And match second_store_prices_row.women_infant_child_flg == "N"

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service_payload.json')
    * set pricing_service_payload.filter.giveAllPrices = true
    * set pricing_service_payload.filter.itemIds[0] = upc
    * set pricing_service_payload.filter.division = division
    * set pricing_service_payload.filter.store = store

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:com/krogerqa/oneppc/posh/features/pricing-service-call.feature') pricing_service_payload
    * def pricingServiceResponse = pricingServiceCall.response

    #Validations to confirm information from the FIRST price is correct in PRICING SERVICE
    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].storePrices[0].displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].storePrices[0].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].storePrices[0].price.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].storePrices[0].orderBy == orderByLowerCase
    And match pricingServiceResponse[0].storePrices[0].sellBy == sellByLowerCase
    And match pricingServiceResponse[0].storePrices[0].womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].feeLinksCd == "0000"
    And match pricingServiceResponse[0].storePrices[0].healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].storePrices[0].tareWeightCd == "0"
    And match pricingServiceResponse[0].storePrices[0].restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].storePrices[0].quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].priceRequiredFlg == "N"
    #And match pricingServiceResponse[0].store.fsaFlg == "<fsa_flg>"
    And match pricingServiceResponse[0].storePrices[0].inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].storePrices[0].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].storePrices[0].modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].storePrices[0].upcType == "BASE"
    And match pricingServiceResponse[0].storePrices[0].eventType == "<type-of-event>"
    And match pricingServiceResponse[0].storePrices[0].referenceNFor == 1
    And match pricingServiceResponse[0].storePrices[0].price.regular.unitPrice == new_price
    And match pricingServiceResponse[0].storePrices[0].price.regular.nFor.count == 1
    And match pricingServiceResponse[0].storePrices[0].price.regular.nFor.price == new_price
    And match pricingServiceResponse[0].storePrices[0].price.promo.unitPrice  == (promoPrice/promoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].storePrices[0].price.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].storePrices[0].price.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].storePrices[0].price.promo.quantityLimit  == maxCpn
    And match pricingServiceResponse[0].storePrices[0].price.promo.nFor.count  == promoNFor
    And match pricingServiceResponse[0].storePrices[0].price.promo.nFor.price  == promoPrice
    And match pricingServiceResponse[0].storePrices[0].price.promo.linkedOfferCode  == cpnNo

    #Validations to confirm information from the SECOND price is correct in PRICING SERVICE
    And match pricingServiceResponse[0].storePrices[1].displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].storePrices[1].location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].storePrices[1].price.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == second_effective_date
    And match pricingServiceResponse[0].storePrices[1].orderBy == orderByLowerCase
    And match pricingServiceResponse[0].storePrices[1].sellBy == sellByLowerCase
    And match pricingServiceResponse[0].storePrices[1].womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].storePrices[1].feeLinksCd == "0000"
    And match pricingServiceResponse[0].storePrices[1].healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].storePrices[1].tareWeightCd == "0"
    And match pricingServiceResponse[0].storePrices[1].restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].storePrices[1].quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].storePrices[1].priceRequiredFlg == "N"
    #And match pricingServiceResponse[0].store.fsaFlg == "<fsa_flg>"
    And match pricingServiceResponse[0].storePrices[1].inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].storePrices[1].source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].storePrices[1].modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].storePrices[1].upcType == "BASE"
    And match pricingServiceResponse[0].storePrices[1].eventType == "<type-of-event>"
    And match pricingServiceResponse[0].storePrices[1].referenceNFor == 1
    And match pricingServiceResponse[0].storePrices[1].price.regular.unitPrice == secondPrice
    And match pricingServiceResponse[0].storePrices[1].price.regular.nFor.count == 1
    And match pricingServiceResponse[0].storePrices[1].price.regular.nFor.price == secondPrice
    And match pricingServiceResponse[0].storePrices[1].price.promo.unitPrice  == (secondPromoPrice/secondPromoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].storePrices[1].price.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == second_expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].storePrices[1].price.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == second_promo_effective_date
    And match pricingServiceResponse[0].storePrices[1].price.promo.quantityLimit  == secondMaxCpn
    And match pricingServiceResponse[0].storePrices[1].price.promo.nFor.count  == secondPromoNFor
    And match pricingServiceResponse[0].storePrices[1].price.promo.nFor.price  == secondPromoPrice
    And match pricingServiceResponse[0].storePrices[1].price.promo.linkedOfferCode  == secondCpnNo

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def delete_store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def delete_store_prices_row = get[0] delete_store_prices_list[0:]
    And match delete_store_prices_row.count == 0

    Examples:
      | api-event-call                        | type-of-event                   | fsa_flg |
      | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       |
      | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       |
      | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    |

  @smoke @regression
  Scenario Outline: Validate Pricing service returns the correct ONLY the current price if we send "false" in the "giveAllPrices" property.
    * def upc = "0019235703712"
    * def new_price = 4.5
    * def promoPrice = 8
    * def promoNFor = 2
    * def promoEffective = "10/22/2024"
    * def promoExpiration = "01/22/2025"
    * def maxCpn = 99
    * def cpnNo = "987654324"

    * def secondPrice = 6
    * def secondPromoPrice = 5
    * def secondPromoNFor = 1
    * def secondPromoEffective = "01/23/2025"
    * def secondPromoExpiration = "02/22/2025"
    * def secondMaxCpn = 50
    * def secondCpnNo = "202410222"
    * def secondRegEffectiveDate = "01/10/2025"

    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = upc
    * set upsert_price_info_payload.regularPrice = new_price
    * set upsert_price_info_payload.promoPrice = promoPrice
    * set upsert_price_info_payload.promoNFor = promoNFor
    * set upsert_price_info_payload.promoEffectiveDate = promoEffective
    * set upsert_price_info_payload.promoExpirationDate = promoExpiration
    * set upsert_price_info_payload.maxCpnQty = maxCpn
    * set upsert_price_info_payload.cpnNo = cpnNo
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy from one_ppc_item_attributes table
    * def orderBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def orderBy_item_attributes_row = get[0] orderBy_item_attributes_list[0:]
    * def orderBy = orderBy_item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)

    #Get sellBy from one_ppc_item_attributes table
    * def sellBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def sellBy_item_attributes_row = get[0] sellBy_item_attributes_list[0:]
    * def sellBy = sellBy_item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-01-10T00:00:00Z')]
    * print store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "R014"
    And match store_prices_row.linked_offer_cd == cpnNo
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == promoNFor
    And match store_prices_row.promo_price_amt == promoPrice
    And match store_prices_row.promo_quantity_limit_vlu == maxCpn
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == new_price
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    # Setting up the SECOND test-payload

    * def second_upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set second_upsert_price_info_payload.upc = upc
    * set second_upsert_price_info_payload.effDate = secondRegEffectiveDate
    * set second_upsert_price_info_payload.regularPrice = secondPrice
    * set second_upsert_price_info_payload.promoPrice = secondPromoPrice
    * set second_upsert_price_info_payload.promoNFor = secondPromoNFor
    * set second_upsert_price_info_payload.promoEffectiveDate = secondPromoEffective
    * set second_upsert_price_info_payload.promoExpirationDate = secondPromoExpiration
    * set second_upsert_price_info_payload.maxCpnQty = secondMaxCpn
    * set second_upsert_price_info_payload.cpnNo = secondCpnNo
    * set second_upsert_price_info_payload.untFtrAm = 0
    * set second_upsert_price_info_payload.untPrcSizeCd = null
    * set second_upsert_price_info_payload.untOvdCd = null
    * set second_upsert_price_info_payload.easCd = null


    * def second_effective_date = parser.parseDate(second_upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def second_promo_effective_date = parser.parseDate(second_upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def second_expiration_date = parser.parseDate(second_upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', second_upsert_price_info_payload)

    #Validate store_prices record from the SECOND PRICE in table is correct
    * def second_store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def second_store_prices_row = get[0] second_store_prices_list[?(@.effective_date == '2025-01-10T00:00:00Z')]
    * print second_store_prices_row
    Then match second_store_prices_row.item_id == upc
    * def second_actual_effective_date = parser.parseDate(second_store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match second_actual_effective_date == second_effective_date
    And match second_store_prices_row.average_weight_per_unit_vlu == "null"
    And match second_store_prices_row.buy_qty == "null"
    And match second_store_prices_row.calculated_promo_unit_price_amt == "null"
    And match second_store_prices_row.calculated_regular_unit_price_amt == "null"
    And match second_store_prices_row.coupon_type_cd == ""
    And match second_store_prices_row.default_promo_desc == "null"
    And match second_store_prices_row.display_template_txt == "WhiteTag"
    And match second_store_prices_row.e_vic_flag == "null"
    And match second_store_prices_row.electronic_article_surveillance_cd == "null"
    And match second_store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match second_store_prices_row.epc_calculated_regular_unit_price_amt == "null"
    And match second_store_prices_row.epc_default_promo_desc == "null"
    And match second_store_prices_row.epc_display_template_txt == "null"
    And match second_store_prices_row.epc_linked_offer_cd == "null"
    And match second_store_prices_row.epc_loyalty_flg == "null"
    And match second_store_prices_row.epc_promo_default_description == "null"
    And match second_store_prices_row.epc_promo_effective_ts == "null"
    And match second_store_prices_row.epc_promo_equalized_price_amt == "null"
    And match second_store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match second_store_prices_row.epc_promo_equalized_price_unit == "null"
    And match second_store_prices_row.epc_promo_expiration_ts == "null"
    And match second_store_prices_row.epc_promo_nfor_cnt == "null"
    And match second_store_prices_row.epc_promo_price_amt == "null"
    And match second_store_prices_row.epc_promo_quantity_limit_vlu == "null"
    And match second_store_prices_row.epc_promo_secondary_description == "null"
    And match second_store_prices_row.epc_regular_default_description == "null"
    And match second_store_prices_row.epc_regular_effective_ts == "null"
    And match second_store_prices_row.epc_regular_equalized_price_amt == "null"
    And match second_store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match second_store_prices_row.epc_regular_equalized_price_unit == "null"
    And match second_store_prices_row.epc_regular_expiration_ts == "null"
    And match second_store_prices_row.epc_regular_nfor_cnt == "null"
    And match second_store_prices_row.epc_regular_price_amt == "null"
    And match second_store_prices_row.epc_regular_secondary_description == "null"
    And match second_store_prices_row.epc_type_txt == ""
    And match second_store_prices_row.event_type_cd == "<type-of-event>"
    And match second_store_prices_row.fee_links_cd == "0000"
    And match second_store_prices_row.fsa_flg == "<fsa_flg>"
    And match second_store_prices_row.get_qty == "null"
    And match second_store_prices_row.health_saving_account_flg == "null"
    And match second_store_prices_row.label_cd == "R014"
    And match second_store_prices_row.linked_offer_cd == secondCpnNo
    And match second_store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(second_store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match second_store_prices_row.order_by_dsc == "null"
    And match second_store_prices_row.pct_off_vlu == 0
    And match second_store_prices_row.price_required_flg == "N"
    And match second_store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(second_store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == second_promo_effective_date
    And match second_store_prices_row.promo_equalized_price_amt == "null"
    And match second_store_prices_row.promo_equalized_price_denomination == "null"
    And match second_store_prices_row.promo_equalized_price_unit == "null"
    And match second_store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(second_store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == second_expiration_date
    And match second_store_prices_row.promo_nfor_cnt == secondPromoNFor
    And match second_store_prices_row.promo_price_amt == secondPromoPrice
    And match second_store_prices_row.promo_quantity_limit_vlu == secondMaxCpn
    And match second_store_prices_row.promo_secondary_description == "null"
    And match second_store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(second_store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match second_store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match second_store_prices_row.recall_flg == "null"
    And match second_store_prices_row.reduced_price_amt == 0
    And match second_store_prices_row.reduced_qty_cnt == 0
    And match second_store_prices_row.reference_price_amt == "null"
    And match second_store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(second_store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == second_effective_date
    And match second_store_prices_row.regular_equalized_price_amt == "null"
    And match second_store_prices_row.regular_equalized_price_denomination == "null"
    And match second_store_prices_row.regular_equalized_price_unit == "null"
    And match second_store_prices_row.regular_equivalized_unit_price == "null"
    And match second_store_prices_row.regular_expiration_ts == "null"
    And match second_store_prices_row.regular_nfor_cnt == 1
    And match second_store_prices_row.regular_price_amt == secondPrice
    And match second_store_prices_row.regular_secondary_description == "null"
    And match second_store_prices_row.restricted_sale_item_cd == "00"
    And match second_store_prices_row.sell_by_dsc == "null"
    And match second_store_prices_row.source_cd == "merchandising-price"
    And match second_store_prices_row.tare_weight_cd == "0"
    And match second_store_prices_row.unit_factor_amt == 0
    And match second_store_prices_row.unit_of_measure == "null"
    And match second_store_prices_row.unit_per_cd == "null"
    And match second_store_prices_row.unit_size_cd == "null"
    And match second_store_prices_row.reference_nfor_cnt == 1
    And match second_store_prices_row.upc_type == "BASE"
    And match second_store_prices_row.weight_promo_price_required_flg == "null"
    And match second_store_prices_row.weight_regular_price_required_flg == "null"
    And match second_store_prices_row.women_infant_child_flg == "N"

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service_payload.json')
    * set pricing_service_payload.filter.giveAllPrices = false
    * set pricing_service_payload.filter.itemIds[0] = upc
    * set pricing_service_payload.filter.division = division
    * set pricing_service_payload.filter.store = store

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:com/krogerqa/oneppc/posh/features/pricing-service-call.feature') pricing_service_payload
    * def pricingServiceResponse = pricingServiceCall.response

    #Validations to confirm information from the FIRST price is correct in PRICING SERVICE
    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    #And match pricingServiceResponse[0].store.fsaFlg == "<fsa_flg>"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "<type-of-event>"
    And match pricingServiceResponse[0].store.referenceNFor == 1
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.promo.unitPrice  == (promoPrice/promoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.quantityLimit  == maxCpn
    And match pricingServiceResponse[0].store.promo.nFor.count  == promoNFor
    And match pricingServiceResponse[0].store.promo.nFor.price  == promoPrice
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == cpnNo
    And match pricingServiceResponse[1] == '#notpresent'
    And match pricingServiceResponse[0].store[1] == '#notpresent'

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def delete_store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def delete_store_prices_row = get[0] delete_store_prices_list[0:]
    And match delete_store_prices_row.count == 0

  Examples:
  | api-event-call                        | type-of-event                   | fsa_flg |
  | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       |
  | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       |
  | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    |

  @smoke @regression
  Scenario Outline: Validate Pricing service returns a 204 status code if the price requested doesn't exists.

    * def upc = "0019235703713"
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def delete_store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def delete_store_prices_row = get[0] delete_store_prices_list[0:]
    And match delete_store_prices_row.count == 0

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service_payload.json')
    * set pricing_service_payload.filter.giveAllPrices = <giveAllPrices>
    * set pricing_service_payload.filter.itemIds[0] = upc
    * set pricing_service_payload.filter.division = division
    * set pricing_service_payload.filter.store = store

    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request pricing_service_payload
    When method Post
    Then status 204

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def delete_store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def delete_store_prices_row = get[0] delete_store_prices_list[0:]
    And match delete_store_prices_row.count == 0

    Examples:
    | giveAllPrices |
    | true          |
    | false         |

  @smoke @regression
  Scenario Outline: Validate Pricing service returns a 400 status code with an error message as response if the transactionDate of our payload is earlier than the oldest effective date of the item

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
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy from one_ppc_item_attributes table
    * def orderBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def orderBy_item_attributes_row = get[0] orderBy_item_attributes_list[0:]
    * def orderBy = orderBy_item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)

    #Get sellBy from one_ppc_item_attributes table
    * def sellBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def sellBy_item_attributes_row = get[0] sellBy_item_attributes_list[0:]
    * def sellBy = sellBy_item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2025-01-10T00:00:00Z')]
    * print store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "R014"
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == "null"
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == "null"
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == new_price
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service_payload.json')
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
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def delete_store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def delete_store_prices_row = get[0] delete_store_prices_list[0:]
    And match delete_store_prices_row.count == 0

    Examples:
    | api-event-call                        | type-of-event                   | fsa_flg |
    | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       |
    | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       |
    | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    |

  @smoke @regression
  Scenario Outline: Validate Pricing service returns a future regular price if we send a transaction date in the future.
    #Read and mock the test payload
    * def upc = "0019235703715"
    * def new_price = 99.99
    * def regular_effective_date = "12/01/2025"
    * def transaction_date = "2025-12-02"

    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = upc
    * set upsert_price_info_payload.effDate = regular_effective_date
    * set upsert_price_info_payload.regularPrice = new_price
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy from one_ppc_item_attributes table
    * def orderBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def orderBy_item_attributes_row = get[0] orderBy_item_attributes_list[0:]
    * def orderBy = orderBy_item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)

    #Get sellBy from one_ppc_item_attributes table
    * def sellBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def sellBy_item_attributes_row = get[0] sellBy_item_attributes_list[0:]
    * def sellBy = sellBy_item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2025-12-01T00:00:00Z')]
    * print store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "R014"
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == "null"
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == "null"
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == new_price
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Read and mock the test payload fro Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service_payload.json')
    * set pricing_service_payload.filter.transactionDate = transaction_date
    * set pricing_service_payload.filter.itemIds[0] = upc
    * set pricing_service_payload.filter.division = division
    * set pricing_service_payload.filter.store = store

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:com/krogerqa/oneppc/posh/features/pricing-service-call.feature') pricing_service_payload
    * def pricingServiceResponse = pricingServiceCall.response

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    #And match pricingServiceResponse[0].store.fsaFlg == "<fsa_flg>"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "<type-of-event>"
    And match pricingServiceResponse[0].store.referenceNFor == 1
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def delete_store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def delete_store_prices_row = get[0] delete_store_prices_list[0:]
    And match delete_store_prices_row.count == 0

    Examples:
      | api-event-call                        | type-of-event                   | fsa_flg |
      | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       |
      | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       |
      | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    |

  @smoke @regression
  Scenario Outline: Validate Pricing service returns a future promo price if we send a transaction date in the future.
    #Read and mock the test payload
    * def upc = "0019235703716"
    * def new_price = 3.99
    * def regular_effective_date = "01/01/2025"
    * def promoPrice = 7
    * def promoNFor = 1
    * def promoEffective = "01/22/2025"
    * def promoExpiration = "02/22/2025"
    * def transaction_date = "2025-01-22"
    * def maxCpn = 25
    * def cpnNo = "987654479"

    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = upc
    * set upsert_price_info_payload.effDate = regular_effective_date
    * set upsert_price_info_payload.regularPrice = new_price
    * set upsert_price_info_payload.promoPrice = promoPrice
    * set upsert_price_info_payload.promoNFor = promoNFor
    * set upsert_price_info_payload.promoEffectiveDate = promoEffective
    * set upsert_price_info_payload.promoExpirationDate = promoExpiration
    * set upsert_price_info_payload.maxCpnQty = maxCpn
    * set upsert_price_info_payload.cpnNo = cpnNo
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def promo_effective_date = parser.parseDate(upsert_price_info_payload.promoEffectiveDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")
    * def expiration_date = parser.parseDate(upsert_price_info_payload.promoExpirationDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy from one_ppc_item_attributes table
    * def orderBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def orderBy_item_attributes_row = get[0] orderBy_item_attributes_list[0:]
    * def orderBy = orderBy_item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)

    #Get sellBy from one_ppc_item_attributes table
    * def sellBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def sellBy_item_attributes_row = get[0] sellBy_item_attributes_list[0:]
    * def sellBy = sellBy_item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2025-01-01T00:00:00Z')]
    * print store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "R014"
    And match store_prices_row.linked_offer_cd == cpnNo
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    * def actual_promo_effective_ts = parser.parseDate(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_promo_effective_ts == promo_effective_date
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    * def actual_promo_expiration_ts = parser.parseDate(store_prices_row.promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_promo_expiration_ts == expiration_date
    And match store_prices_row.promo_nfor_cnt == promoNFor
    And match store_prices_row.promo_price_amt == promoPrice
    And match store_prices_row.promo_quantity_limit_vlu == maxCpn
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == new_price
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.reference_nfor_cnt == 1
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Read and mock the test payload fro Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service_payload.json')
    * set pricing_service_payload.filter.itemIds[0] = upc
    * set pricing_service_payload.filter.division = division
    * set pricing_service_payload.filter.store = store
    * set pricing_service_payload.filter.transactionDate = transaction_date

    #Produce pricing service call and store Pricing Service response in a variable
    * def pricingServiceCall = call read('classpath:com/krogerqa/oneppc/posh/features/pricing-service-call.feature') pricing_service_payload
    * def pricingServiceResponse = pricingServiceCall.response

    Then match pricingServiceResponse[0].itemId == upc
    And match pricingServiceResponse[0].store.displayTemplate == "WhiteTag"
    And match pricingServiceResponse[0].store.location.facilityId == facility_id
    * def actual_effective_date = parser.parseDate(pricingServiceResponse[0].store.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match pricingServiceResponse[0].store.orderBy == orderByLowerCase
    And match pricingServiceResponse[0].store.sellBy == sellByLowerCase
    And match pricingServiceResponse[0].store.womenInfantChildFlg == "N"
    And match pricingServiceResponse[0].store.feeLinksCd == "0000"
    And match pricingServiceResponse[0].store.healthSavingAccountFlag == "N"
    And match pricingServiceResponse[0].store.tareWeightCd == "0"
    And match pricingServiceResponse[0].store.restrictedSaleItemCd == "00"
    And match pricingServiceResponse[0].store.quantityRequiredFlg == "N"
    And match pricingServiceResponse[0].store.priceRequiredFlg == "N"
    #And match pricingServiceResponse[0].store.fsaFlg == "<fsa_flg>"
    And match pricingServiceResponse[0].store.inStorePriceChangeFlg == "N"
    And match pricingServiceResponse[0].store.source == "merchandising-price"
    * def actual_modified_ts = parser.parseDate(pricingServiceResponse[0].store.modifiedTS, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match pricingServiceResponse[0].store.upcType == "BASE"
    And match pricingServiceResponse[0].store.eventType == "<type-of-event>"
    And match pricingServiceResponse[0].store.referenceNFor == 1
    And match pricingServiceResponse[0].store.regular.unitPrice == new_price
    And match pricingServiceResponse[0].store.regular.nFor.count == 1
    And match pricingServiceResponse[0].store.regular.nFor.price == new_price
    And match pricingServiceResponse[0].store.promo.unitPrice  == (promoPrice/promoNFor)
    * def pricing_service_promo_expiration_ts = parser.parseDate(pricingServiceResponse[0].store.promo.expirationDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_expiration_ts == expiration_date
    * def pricing_service_promo_effective_ts = parser.parseDate(pricingServiceResponse[0].store.promo.effectiveDate, "yyyy-MM-dd'T'HH:mm:ss.SSSXXX", "yyyy-MM-dd")
    And match pricing_service_promo_effective_ts == promo_effective_date
    And match pricingServiceResponse[0].store.promo.quantityLimit  == maxCpn
    And match pricingServiceResponse[0].store.promo.nFor.count  == promoNFor
    And match pricingServiceResponse[0].store.promo.nFor.price  == promoPrice
    And match pricingServiceResponse[0].store.promo.linkedOfferCode  == cpnNo

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def delete_store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def delete_store_prices_row = get[0] delete_store_prices_list[0:]
    And match delete_store_prices_row.count == 0

    Examples:
    | api-event-call                        | type-of-event                   | fsa_flg |
    | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       |
    | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       |
    | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    |

  @smoke @regression
  Scenario Outline: NEGATIVE / Validate Pricing Service correctky handles errors whenever we send invalid data in the request. (fields: "transactionDate", "facilityId", "giveAllPrices", "division", "store", "level", "itemIds"
    #Read and mock the test payload
    * def upc = "0019235703717"
    * def new_price = 4.50
    * def reg_expected_description = '$' + new_price.toString()
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = upc
    * set upsert_price_info_payload.labelCode = 'R018'
    * set upsert_price_info_payload.regularPrice = new_price
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.referenceNFor = 5

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy from one_ppc_item_attributes table
    * def orderBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def orderBy_item_attributes_row = get[0] orderBy_item_attributes_list[0:]
    * def orderBy = orderBy_item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)

    #Get sellBy from one_ppc_item_attributes table
    * def sellBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def sellBy_item_attributes_row = get[0] sellBy_item_attributes_list[0:]
    * def sellBy = sellBy_item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-01-10T00:00:00Z')]
    * print store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "R018"
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == "null"
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == "null"
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == new_price
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.reference_nfor_cnt == 5
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service_payload.json')
    * set pricing_service_payload.filter.transactionDate = '<example_transaction_date>'
    * set pricing_service_payload.filter.giveAllPrices = <example_giveAllPrices>
    * set pricing_service_payload.filter.division = '<example_division>'
    * set pricing_service_payload.filter.store = '<example_store>'
    * set pricing_service_payload.filter.level = '<example_level>'
    * set pricing_service_payload.filter.itemIds[0] = <example_upc>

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


    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def delete_store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def delete_store_prices_row = get[0] delete_store_prices_list[0:]
    And match delete_store_prices_row.count == 0

  Examples:
  | api-event-call                        | type-of-event                   | fsa_flg | example_upc           | example_division | example_store | example_status_code | example_transaction_date  | example_giveAllPrices  | example_level   | example_title | example_detail                | example_instance | example_type  |
  | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       | '0019235703717'       | 014              | 00406         | 400                 | 2024-01-111               | false                  | store           | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" |
  | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       | '0019235703717'       | 014              | 00406         | 400                 | 2024-01-11                | "fals"                 | store           | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" |
  | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       | '0019235703717'       | 0145             | 00406         | 400                 | 2024-01-11                | false                  | store           | "Bad Request" | "Invalid request content."    | "/price"         | "about:blank" |
  | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       | '0019235703717'       | 014              | 0040          | 400                 | 2024-01-11                | false                  | store           | "Bad Request" | "Invalid request content."    | "/price"         | "about:blank" |
  | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       | '0019235703717'       | 014              | 00406         | 400                 | 2024-01-11                | false                  | stoPLre         | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" |
  | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       | '0019235703717'       | 014              | 00406         | 400                 | 2024-01-111               | false                  | store           | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" |
  | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       | '0019235703717'       | 014              | 00406         | 400                 | 2024-01-11                | "fals"                 | store           | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" |
  | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       | '0019235703717'       | 0145             | 00406         | 400                 | 2024-01-11                | false                  | store           | "Bad Request" | "Invalid request content."    | "/price"         | "about:blank" |
  | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       | '0019235703717'       | 014              | 0040          | 400                 | 2024-01-11                | false                  | store           | "Bad Request" | "Invalid request content."    | "/price"         | "about:blank" |
  | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       | '0019235703717'       | 014              | 00406         | 400                 | 2024-01-11                | false                  | stoPLre         | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" |
  | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    | '0019235703717'       | 014              | 00406         | 400                 | 2024-01-111               | false                  | store           | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" |
  | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    | '0019235703717'       | 014              | 00406         | 400                 | 2024-01-11                | "fals"                 | store           | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" |
  | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    | '0019235703717'       | 0145             | 00406         | 400                 | 2024-01-11                | false                  | store           | "Bad Request" | "Invalid request content."    | "/price"         | "about:blank" |
  | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    | '0019235703717'       | 014              | 0040          | 400                 | 2024-01-11                | false                  | store           | "Bad Request" | "Invalid request content."    | "/price"         | "about:blank" |
  | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    | '0019235703717'       | 014              | 00406         | 400                 | 2024-01-11                | false                  | stoPLre         | "Bad Request" | "Failed to read HTTP message" | "/price"         | "about:blank" |


  @smoke @regression
  Scenario Outline: NEGATIVE / Validate Pricing Service correctky handles errors whenever we send an invalid upc in the request.
    #Read and mock the test payload
    * def upc = "0019235703718"
    * def new_price = 6.50
    * def reg_expected_description = '$' + new_price.toString()
    * def upsert_price_info_payload = read('classpath:/com/krogerqa/oneppc/data/upsert_price_info_regular_retail_only.json')
    * set upsert_price_info_payload.upc = upc
    * set upsert_price_info_payload.labelCode = 'R018'
    * set upsert_price_info_payload.regularPrice = new_price
    * set upsert_price_info_payload.untFtrAm = 0
    * set upsert_price_info_payload.untPrcSizeCd = null
    * set upsert_price_info_payload.untOvdCd = null
    * set upsert_price_info_payload.easCd = null
    * set upsert_price_info_payload.referenceNFor = 5

    * def division = upsert_price_info_payload.division
    * def store = upsert_price_info_payload.store
    * def effective_date = parser.parseDate(upsert_price_info_payload.effDate, "MM/dd/yyyy", "yyyy-MM-dd", "UTC")

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Produce upsert_price_info in desp
    * karate.call('<api-event-call>', upsert_price_info_payload)

    #Get facility id
    * def dlt_facility_id_xref_list = cassandra_utility.query(cassandra_session, "select facility_id from one_ppc_dlt_facility_id_xref where division_id = '" + division + "' and store_id = '" + store + "';")
    * def dlt_facility_id_xref_row = get[0] dlt_facility_id_xref_list[0:]
    * def facility_id = dlt_facility_id_xref_row.facility_id

    #Get orderBy from one_ppc_item_attributes table
    * def orderBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT order_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def orderBy_item_attributes_row = get[0] orderBy_item_attributes_list[0:]
    * def orderBy = orderBy_item_attributes_row.order_by
    * def orderBy = orderBy ? orderBy : ''
    * def orderByLowerCase = karate.lowerCase(orderBy)

    #Get sellBy from one_ppc_item_attributes table
    * def sellBy_item_attributes_list = cassandra_utility.query(cassandra_session, "SELECT sell_by FROM one_ppc_item_attributes WHERE item_id = '" + upc + "';")
    * def sellBy_item_attributes_row = get[0] sellBy_item_attributes_list[0:]
    * def sellBy = sellBy_item_attributes_row.sell_by
    * def sellBy = sellBy ? sellBy : ''
    * def sellByLowerCase = karate.lowerCase(sellBy)

    #Validate store_prices record in table
    * def store_prices_list = cassandra_utility.query(cassandra_session, "select * from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def store_prices_row = get[0] store_prices_list[?(@.effective_date == '2024-01-10T00:00:00Z')]
    * print store_prices_row
    Then match store_prices_row.item_id == upc
    * def actual_effective_date = parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_effective_date == effective_date
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.coupon_type_cd == ""
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.display_template_txt == "WhiteTag"
    And match store_prices_row.e_vic_flag == "null"
    And match store_prices_row.electronic_article_surveillance_cd == "null"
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
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_type_txt == ""
    And match store_prices_row.event_type_cd == "<type-of-event>"
    And match store_prices_row.fee_links_cd == "0000"
    And match store_prices_row.fsa_flg == "<fsa_flg>"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.label_cd == "R018"
    And match store_prices_row.linked_offer_cd == ""
    And match store_prices_row.loyalty_flg == "null"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.pct_off_vlu == 0
    And match store_prices_row.price_required_flg == "N"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_effective_ts == "null"
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_expiration_ts == "null"
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.quantity_required_flg == "N"
    * def actual_real_time_price_adjustment_effective_ts = parser.parseDate(store_prices_row.real_time_price_adjustment_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_real_time_price_adjustment_effective_ts == "9999-12-31"
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "null"
    And match store_prices_row.recall_flg == "null"
    And match store_prices_row.reduced_price_amt == 0
    And match store_prices_row.reduced_qty_cnt == 0
    And match store_prices_row.reference_price_amt == "null"
    And match store_prices_row.regular_default_description == "null"
    * def actual_regular_effective_ts = parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd")
    And match actual_regular_effective_ts == effective_date
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"
    And match store_prices_row.regular_expiration_ts == "null"
    And match store_prices_row.regular_nfor_cnt == 1
    And match store_prices_row.regular_price_amt == new_price
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.restricted_sale_item_cd == "00"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.source_cd == "merchandising-price"
    And match store_prices_row.tare_weight_cd == "0"
    And match store_prices_row.unit_factor_amt == 0
    And match store_prices_row.unit_of_measure == "null"
    And match store_prices_row.unit_per_cd == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.reference_nfor_cnt == 5
    And match store_prices_row.upc_type == "BASE"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.women_infant_child_flg == "N"

    #Fetch message from Output topic
    #Validate of the json message

    #Read and mock the test payload for Pricing Service
    * def pricing_service_payload = read('classpath:/com/krogerqa/oneppc/data/pricing_service_payload.json')
    * set pricing_service_payload.filter.itemIds[0] = "00192357037180"

    Given url pricing_service_host
    And header Content-Type = 'application/json'
    And request pricing_service_payload
    When method Post
    Then status <example_status_code>

    #Cleaning out the existing data with delete_price_info in desp
    * karate.call('delete-price-info.feature', {"upc": upc, "division": division, "store": store})

    #Validate no records found in store_prices
    * def delete_store_prices_list = cassandra_utility.query(cassandra_session, "select count(*) from one_ppc_store_prices where facility_id = '" + facility_id + "' and item_id = '" + upc + "' ALLOW FILTERING;")
    * def delete_store_prices_row = get[0] delete_store_prices_list[0:]
    And match delete_store_prices_row.count == 0

    Examples:
      | api-event-call                        | type-of-event                   | fsa_flg | example_status_code |
      | upsert-price-info.feature             | STORE_PRICE_UPDATE_EVENT        | N       | 204                 |
      | upsert-ace-immediate-event.feature    | STORE_PRICE_ACE_IMMEDIATE_EVENT | N       | 204                 |
      | upsert-full-load-event.feature        | STORE_PRICE_FULL_LOAD_EVENT     | null    | 204                 |