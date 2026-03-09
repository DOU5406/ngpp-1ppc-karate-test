Feature: test data generator

  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    * def test_utility = Java.type('com.krogerqa.oneppc.utils.TestUtility')

  @test_data_generator
  Scenario: Test data generator

    * def cassandraPath = 'classpath:/com/krogerqa/oneppc/common/cassandra-db.feature'

    * def query_until =
      """
      function(query, untilIsEmpty) {
        var attempts = 0;
        var maxAttempts = 3;
        while (attempts < maxAttempts) {
          var result = karate.call(cassandraPath + "@select_count", {query: query});
          var count = result.row.count;
          karate.log(result);
          if (untilIsEmpty) {
            if (count == 0) {
              return;
            }
          } else {
            if (count > 0) {
              return;
            }
          }
          attempts++;
          test_utility.sleep(3);
        }
      }
      """

    * def set_item_attributes =
      """
      function(event) {
        karate.call(cassandraPath + '@delete_item_attribute', {item_id: event.item_id});
        karate.call(cassandraPath + '@insert_item_attribute', {json: event});
      }
      """

    * def set_upsert_price_info =
      """
      function(event) {
        var upc = event.upc;
        var division = event.division;
        var store = event.store;
      //Get facility id
        var facility_id = karate.call(cassandraPath + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id
      //Validate event applied
        karate.call(cassandraPath + '@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": "STORE_PRICE_UPDATE_EVENT"});
      }
      """

    * def set_regional_regular_update =
      """
      function(event) {
        var upc = event.upc;
        var cluster_code = event.clusterCode;
        var effective_date = parser.parseDate(event.effectiveDate, "yyyy-MM-dd'T'00:00:00'Z'");
        //Validate event applied
        karate.call(cassandraPath + '@select_exist_regional_combined_prices', {"cluster_code": cluster_code, "item_id": upc, "effective_date": effective_date});
      }
      """

    * def set_regional_regular_delete =
    """
        function(item_id, cluster_code) {
            query_until("select count(*) from one_ppc_regional_combined_prices where cluster_code = '" + cluster_code + "' and item_id = '" + item_id + "' ALLOW FILTERING;", true);
        }
    """

    * def set_linked_offer_upsert =
      """
      function(event) {
        var division = event.cpurKma;
        var linked_offer_cd = event.cpurCoupon;
      //Validate linked offer applied
        karate.call(cassandraPath + '@select_exist_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd});
      }
      """

    * def set_linked_offer_delete =
      """
      function(division_id, linked_offer_cd) {
        query_until("select count(*) from one_ppc_local_price_linked_offer_details_lkp where division_id = '" + division_id + "' and linked_offer_cd = '" + linked_offer_cd + "' ALLOW FILTERING;", true);
      }
      """

    * def set_spa_epc_netvalue_create_modify =
      """
      function(event) {
        var upc = event.jsonPayload.itemId[0]
        var division = event.jsonPayload.division
        var store = event.jsonPayload.store
        var type = event.type
      //Get facility id
        var facility_id = karate.call(cassandraPath + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id
      //Validate event applied
        karate.call(cassandraPath + '@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": type})
      }
      """

    * def set_epcs =
      """
      function(event) {
        var division = event.emergencyPriceChanges[0].division;
        var store = event.emergencyPriceChanges[0].store;
        var type = event.emergencyPriceChanges[0].eventType;
        var cpn = event.emergencyPriceChanges[0].linkedOffer !== undefined ? event.emergencyPriceChanges[0].linkedOffer : null;
        var cpn_13_digit = cpn !== null && cpn.length == 13 ? cpn : "00100000" + cpn;
        var upc = event.emergencyPriceChanges[0].itemId !== undefined ? event.emergencyPriceChanges[0].itemId : find_gtin_from_previous_events_for_epc(events, cpn, cpn_13_digit);
      //Get facility id
        var facility_id = karate.call(cassandraPath + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id
      //Validate event applied
        karate.call(cassandraPath + '@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": type});
      }
      """

    #Find gtin from previous events (UPSERT_PRICE_INFO, SPA_EPC_NETVALUE_CREATE, SPA_EPC_NETVALUE_MODIFY, INSERT_LINKED_OFFER)
    * def find_gtin_from_previous_events_for_epc =
      """
      function(events, linked_offer, linked_offer_13_digit) {
      //events is defined at scenario level
        if (events.length) {
          for (const event of events) {
            if (event.eventHeader !== undefined && event.eventHeader.type == 'UPSERT_PRICE_INFO' && event.cpnNo == linked_offer) {
              return event.upc;
            }
            if (event.type !== undefined && event.type == 'SPA_EPC_NETVALUE_CREATE' || event.type == 'SPA_EPC_NETVALUE_MODIFY' && event.linkCode == linked_offer) {
              return event.jsonPayload.itemId[0];
            }
            if (event.emergencyPriceChanges !== undefined && event.emergencyPriceChanges[0].eventType == 'INSERT_LINKED_OFFER' &&
              (event.emergencyPriceChanges[0].linkedOffer == linked_offer || event.emergencyPriceChanges[0].linkedOffer == linked_offer_13_digit)) {
              return event.emergencyPriceChanges[0].itemId;
            }
          }
          return null;
        }
      }
      """

    * def produce_events =
      """
      function(event) {
        function isEventType(type) {
          return event.eventHeader && event.eventHeader.type === type;
        }

        function isType(type) {
          return event.type && event.type === type;
        }

      // Price Info Events
        if (isEventType('UPSERT_PRICE_INFO')) {
          karate.call('classpath:com/krogerqa/oneppc/posh/features/upsert-price-info-event.feature', event);
          set_upsert_price_info(event);
          return;
        }

        if (isEventType('DELETE_PRICE_INFO')) {
          karate.call('classpath:com/krogerqa/oneppc/posh/features/delete-price-info-event.feature', event);
          return;
        }

      // Regional Events
        if (isEventType('REGIONAL_REGULAR_UPDATE')) {
          karate.call('classpath:com/krogerqa/oneppc/regional/regular/features/upsert_regional_regular.feature', event);
          set_regional_regular_update(event);
          return;
        }

        if (isEventType('REGIONAL_REGULAR_DELETE')) {
          var item_id = event.upc;
          var cluster_code = event.clusterCode;
          karate.call('classpath:com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', {"upc": item_id, "clusterCode": cluster_code, "effectiveDate": event.effective_date});
          set_regional_regular_delete(item_id, cluster_code);
          return;
        }

      // Linked Offer
        if (isEventType('LINKED_OFFER_UPSERT_DETAILS')) {
          karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', event);
          set_linked_offer_upsert(event);
          return;
        }

        if (isEventType('LINKED_OFFER_DELETE_DETAILS')) {
          var division = event.cpurKma;
          var linked_offer_cd = event.cpurCoupon;
          karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-delete-event.feature', {division_id: division, linked_offer_cd: linked_offer_cd});
          set_linked_offer_delete(division, linked_offer_cd);
          return;
        }

      // Base Trailer Lookup
        if (isType('BASE_TRAILER_INSERT')) {
          karate.call(cassandraPath + '@insert_base_trailer_lkp', {
            trailer_item_id: event.trailer_item_id,
            base_item_id: event.base_item_id
          });
          return;
        }

        if (isType('BASE_TRAILER_DELETE')) {
          karate.call(cassandraPath + '@delete_base_trailer_lkp', {
            trailer_item_id: event.trailer_item_id
          });
          return;
        }

      // SPA EPC Events
        if (isType('SPA_EPC_NETVALUE_CREATE') || isType('SPA_EPC_NETVALUE_MODIFY')) {
          karate.call('classpath:com/krogerqa/oneppc/nonposh/spa/features/spa.feature', event);
          set_spa_epc_netvalue_create_modify(event);
          return;
        }

      // Item Attributes
        if (isType('UPSERT_ITEM_ATTR')) {
          set_item_attributes(event);
          return;
        }

        if (isType('DELETE_ITEM_ATTR')) {
          karate.call(cassandraPath + '@delete_item_attribute', {
            item_id: event.item_id
          });
          return;
        }

      // Emergency Price Changes
        if (event.hasOwnProperty('emergencyPriceChanges')) {
          karate.call('classpath:com/krogerqa/oneppc/nonposh/epc/features/epc.feature', event);
          set_epcs(event);
          return;
        }

      // Fallback
        karate.log('Invalid or unhandled event', event);
      }
      """

    # call the create_data with the events array to Create/Delete the Basket Test Data
    And karate.log('Producing Events:', events)
    And karate.forEach(events, produce_events)