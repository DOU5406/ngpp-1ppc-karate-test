Feature: Desp consumer

  Background:
    * def DespConsumer = Java.type('com.krogerqa.oneppc.utils.DespConsumer')
    * def testUtility = Java.type('com.krogerqa.oneppc.utils.TestUtility')
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def special_date_parser =
    """
      function(date, target_format) {
        if (date.contains("T00:00:00Z")) {
          var date_without_time = date.replace("T00:00:00Z", "")
          return parser.parseDate(date_without_time, "yyyy-MM-dd") + "T00:00:00.000Z"
        } else {
            return parser.parseDate(date, target_format)
        }
      }
    """
    * def parse_promo_effective_date =
      """
      function(promo_flag, epc_promo_flag, epc_promo_effective_ts, promo_effective_ts) {
        if (!promo_flag) {
          return '#notpresent'
        } else if (epc_promo_flag) {
          return special_date_parser(epc_promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'")
        } else {
            return special_date_parser(promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'")
        }
      }
      """

  @init
  Scenario: Initiate Desp consumer
    * def desp_consumer = new DespConsumer()
    * desp_consumer.start()

  @get_message
  Scenario: Get Kafka message from DESP
    * def desp_consumer = karate.get('desp_consumer')
    And json message = desp_consumer.getMessages(arg)
    And karate.log(message)

  @sleep
  Scenario: give time for consumer to initiate
    * testUtility.sleep(5)

  @validate_upsert_price_info
  Scenario: validate DESP message based on the store_prices table
    Given def message = desp_message
    And def facility_id = message.facilityId
    And def store_price = store_prices_row
    And def payload_type = type
    * def promo_flg = (store_prices_row.epc_linked_offer_cd != "" && store_prices_row.epc_linked_offer_cd != "null") || (store_prices_row.linked_offer_cd != "" && store_prices_row.linked_offer_cd != "null")

    #Header message fields
    Then match message.eventHeader contains {id:'#notnull', time: '#notnull', type:'#notnull', source: '1PPC_STORE_PRICE'}
    Then match message.eventHeader.type == payload_type

    #Overall message fields
    And match message.itemId == store_prices_row.item_id
    And match message.division == division
    And match message.store == store
    And match message.facilityId == store_prices_row.facility_id
    And match message.effectiveDate == parser.parseDate(store_prices_row.effective_date, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd") + "T00:00:00.000Z"
    And match message.displayTemplateTxt == store_prices_row.epc_display_template_txt != "null" ? store_prices_row.epc_display_template_txt : store_prices_row.display_template_txt
    And match message.labelCd == store_prices_row.label_cd != "null" ? store_prices_row.label_cd : '#null'
    And match message.womenInfantChildFlg == store_prices_row.women_infant_child_flg != "null" ? store_prices_row.women_infant_child_flg : '#null'
    And match message.unitFactorAmt == store_prices_row.unit_factor_amt != "null" ? store_prices_row.unit_factor_amt : '#null'
    And match message.inStorePriceChangeFlg == "N"
    And match message.priceRequiredFlg == store_prices_row.price_required_flg != "null" ? store_prices_row.price_required_flg : '#null'
    And match message.restrictedSaleItemCd == store_prices_row.restricted_sale_item_cd != "null" ? store_prices_row.restricted_sale_item_cd : '#null'
    And match message.fsaFlg == store_prices_row.fsa_flg != "null" ? store_prices_row.fsa_flg : '#null'
    And match message.electronicArticleSurveillanceCd == store_prices_row.electronic_article_surveillance_cd != "null" ? store_prices_row.electronic_article_surveillance_cd : '#null'
    And match message.upcType == store_prices_row.upc_type != "null" ? store_prices_row.upc_type : '#null'
    And match message.referencePriceAmt == store_prices_row.reference_price_amt != "null" ? store_prices_row.reference_price_amt : '#null'
    And match message.referenceNFor == store_prices_row.reference_nfor_cnt != "null" ? store_prices_row.reference_nfor_cnt : '#null'
    And match message.twoTierEligibleFlag == store_prices_row.two_tier_eligible_flag != "null" ? store_prices_row.two_tier_eligible_flag : '#null'
    And match message.calculatedReferenceUnitPriceAmt == store_prices_row.reference_nfor_cnt != "#notpresent" && store_prices_row.reference_price_amt != "#notpresent" && store_prices_row.two_tier_eligible_flag == 'Y' ? (store_prices_row.reference_price_amt / store_prices_row.reference_nfor_cnt )  : '#null'

    #Regular price fields
    And match message.regular.regularPriceAmt == store_prices_row.epc_regular_price_amt != "null" ? store_prices_row.epc_regular_price_amt : store_prices_row.regular_price_amt
    And match message.regular.regularNForCnt == store_prices_row.epc_regular_price_amt != "null" ? store_prices_row.epc_regular_nfor_cnt : store_prices_row.regular_nfor_cnt
    And match message.regular.regularEffectiveTs == store_prices_row.epc_regular_price_amt != "null" ? store_prices_row.epc_regular_effective_ts == message.regular.regularEffectiveTs ? store_prices_row.epc_regular_effective_ts : parser.parseDateTime(store_prices_row.epc_regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'") : parser.parseDate(store_prices_row.regular_effective_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd") + "T00:00:00.000Z"
    And match message.regular.regularEqualizedPriceAmt == store_prices_row.epc_regular_price_amt != "null" ? store_prices_row.epc_regular_equalized_price_amt != "null" ? store_prices_row.epc_regular_equalized_price_amt : 0.0 : store_prices_row.regular_equalized_price_amt != "null" ? store_prices_row.regular_equalized_price_amt : '#null'
    And match message.regular.regularEqualizedPriceDenomination == store_prices_row.epc_regular_price_amt != "null" ? store_prices_row.epc_regular_equalized_price_denomination != "null" ? store_prices_row.epc_regular_equalized_price_denomination : '#null' : store_prices_row.regular_equalized_price_denomination != "null" ? store_prices_row.regular_equalized_price_denomination:'#null'
    And match message.regular.regularEqualizedPriceUnit == store_prices_row.epc_regular_price_amt != "null" ? store_prices_row.epc_regular_equalized_price_unit != "null" ? store_prices_row.epc_regular_equalized_price_unit : '#null'  : store_prices_row.regular_equalized_price_unit != "null" ? store_prices_row.regular_equalized_price_unit:'#null'

    #Promo price fields
    And match message.promo == promo_flg ? '#notnull' : null
    * def epc_promo_flg = store_prices_row.epc_promo_price_amt != "null"
    And match message.promo.promoPriceAmt == !promo_flg ? '#notpresent' : epc_promo_flg ? store_prices_row.epc_promo_price_amt : store_prices_row.promo_price_amt
    And match message.promo.promoNForCnt == !promo_flg ? '#notpresent' : epc_promo_flg ? store_prices_row.epc_promo_nfor_cnt : store_prices_row.promo_nfor_cnt
    And match message.promo.linkedOfferCd == !promo_flg ? '#notpresent' : epc_promo_flg ? store_prices_row.epc_linked_offer_cd : store_prices_row.linked_offer_cd
    And match message.promo.promoEffectiveTs == parse_promo_effective_date(promo_flg, epc_promo_flg, store_prices_row.epc_promo_effective_ts, store_prices_row.promo_effective_ts)
    #!promo_flg ? '#notpresent' : epc_promo_flg ? special_date_parser(store_prices_row.epc_promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'") : special_date_parser(store_prices_row.promo_effective_ts, "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'")
    And match message.promo.promoExpirationTs == !promo_flg ? '#notpresent' : epc_promo_flg ?  store_prices_row.epc_promo_expiration_ts == message.promo.promoExpirationTs ? store_prices_row.epc_promo_expiration_ts : parser.parseDateTime(store_prices_row.epc_promo_expiration_ts, "yyyy-MM-dd'T'HH:mm:ss'Z'", "yyyy-MM-dd'T'HH:mm:ss.SSS'Z'") : store_prices_row.promo_expiration_ts
    And match message.promo.promoEqualizedPriceAmt == !promo_flg ? '#notpresent' : epc_promo_flg ? store_prices_row.epc_promo_equalized_price_amt != "null" ? store_prices_row.epc_promo_equalized_price_amt : '#null' : store_prices_row.promo_equalized_price_amt != "null" ? store_prices_row.promo_equalized_price_amt : '#null'
    And match message.promo.promoEqualizedPriceDenomination == !promo_flg ? '#notpresent' : epc_promo_flg ? store_prices_row.epc_promo_equalized_price_denomination != "null" ? store_prices_row.epc_promo_equalized_price_denomination : '#null' : store_prices_row.promo_equalized_price_denomination != "null" ? store_prices_row.promo_equalized_price_denomination : '#null'
    And match message.promo.promoEqualizedPriceUnit == !promo_flg ? '#notpresent' : epc_promo_flg ? store_prices_row.epc_promo_equalized_price_unit != "null" ? store_prices_row.epc_promo_equalized_price_unit : '#null' : store_prices_row.promo_equalized_price_unit != "null" ? store_prices_row.promo_equalized_price_unit : '#null'
    And match message.promo.promoQuantityLimitVlu == !promo_flg ? '#notpresent' : epc_promo_flg ? store_prices_row.promo_quantity_limit_vlu + "" : '#null'
    And match message.promo.couponTypeCd == !promo_flg ? '#notpresent' : store_prices_row.coupon_type_cd


