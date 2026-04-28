Feature: create test payloads

  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')

  @test_data_generator
  Scenario: Test data generator
    # This array will store the collection of final payloads
    * def final_payloads = []

    # This function removes the '#notpresent' key, value pairs from the table
    * def removeNotPresent =
      """
      function(json) {
        var cleaned = {};
        karate.forEach(Object.keys(json), function(key) {
          if (json[key] != '#notpresent' && key != 'id') {
            cleaned[key] = json[key]}
        });
        return cleaned}
      """
    * def dataPath = 'classpath:com/krogerqa/oneppc/data/'
    # This function merges the json objects created from the table into the required sample event payloads
    * def merge_payloads =
      """
      function(json) {
        var cleaned = removeNotPresent(json);
        switch (json.event) {
          case 'UPSERT_PRICE_INFO':
            var sample_json = read(dataPath + 'upsert_price_info.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'HT_UPSERT_PRICE_INFO':
            var sample_json = read(dataPath + 'ht_upsert_price_info.json');
            var merged_tmp = karate.merge(sample_json.jsonPayload, cleaned);
            delete merged_tmp.event;
            sample_json.jsonPayload = merged_tmp;
            var merged = sample_json;
            break;
          case 'DELETE_PRICE_INFO':
            var sample_json = read(dataPath + 'delete_price_info.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'HT_DELETE_PRICE_INFO':
            var sample_json = read(dataPath + 'ht_delete_price_info.json');
            var merged_tmp = karate.merge(sample_json.jsonPayload, cleaned);
            delete merged_tmp.event;
            sample_json.jsonPayload = merged_tmp;
            var merged = sample_json;
            break;
          case 'INSERT_REGULAR':
            var sample_json = read(dataPath + 'insert_regular.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'INSERT_REGULAR_WITH_PROMO_DELETE':
            var sample_json = read(dataPath + 'insert_regular_with_promo_delete.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'INSERT_PROMO':
            var sample_json = read(dataPath + 'insert_promo.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'INSERT_LINKED_OFFER':
            var sample_json = read(dataPath + 'insert_linked_offer.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'INSERT_REGULAR_BY_LINKED_OFFER':
            var sample_json = read(dataPath + 'insert_regular_by_linked_offer.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'INSERT_CENTSOFF_BY_LINKED_OFFER':
            var sample_json = read(dataPath + 'insert_centsoff_by_linked_offer.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'INSERT_PERCENTOFF_BY_LINKED_OFFER':
            var sample_json = read(dataPath + 'insert_percentoff_by_linked_offer.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'DELETE_PROMO':
            var sample_json = read(dataPath + 'delete_promo.json');
            var merged_tmp = karate.merge(sample_json.emergencyPriceChanges[0], cleaned);
            delete merged_tmp.event;
            sample_json.emergencyPriceChanges[0] = merged_tmp;
            var merged = sample_json;
            break;
          case 'SPA_EPC_NETVALUE_MODIFY':
            var sample_json = read(dataPath + 'spa_epc_netvalue_modify.json');
            var merged_tmp = karate.merge(sample_json.jsonPayload, cleaned);
            delete merged_tmp.event;
            sample_json.jsonPayload = merged_tmp;
            var merged = sample_json;
            break;
          case 'SPA_EPC_NETVALUE_CREATE':
            var sample_json = read(dataPath + 'spa_epc_netvalue_create.json');
            var merged_tmp = karate.merge(sample_json.jsonPayload, cleaned);
            delete merged_tmp.event;
            sample_json.jsonPayload = merged_tmp;
            var merged = sample_json;
            break;
          case 'PRICING_SERVICE':
            var sample_json = read(dataPath + 'pricing_service.json');
            var merged_tmp = karate.merge(sample_json.filter, cleaned);
            delete merged_tmp.event;
            sample_json.filter = merged_tmp;
            var merged = sample_json;
            break;
          case 'REGIONAL_REGULAR':
            var sample_json = read(dataPath + 'upsert_regional_regular.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'REGIONAL_REGULAR_DELETE':
            var sample_json = read(dataPath + 'regional_regular_delete.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'SPA_MODERNIZATION':
            var sample_json = read(dataPath + 'spa_modernization.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'LINKED_OFFER_UPSERT_DETAILS':
            var sample_json = read(dataPath + 'linked_offer_upsert.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'LINKED_OFFER_DELETE_DETAILS':
            var sample_json = read(dataPath + 'linked_offer_delete.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'REM_UPSERT':
            var sample_json = read(dataPath + 'rem.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'UPSERT_ITEM_ATTR':
            var sample_json = read(dataPath + 'upsert_item_attributes.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'DELETE_ITEM_ATTR':
            var sample_json = read(dataPath + 'delete_item_attributes.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'BASE_TRAILER_DELETE':
            var sample_json = {"type": "BASE_TRAILER_DELETE", "trailer_item_id": "2025071500001", "base_item_id": "2025071500001"};
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'BASE_TRAILER_INSERT':
            var sample_json = {"type": "BASE_TRAILER_INSERT", "trailer_item_id": "2025071500001", "base_item_id": "2025071500001"};
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'SPA_API_CONSUMER_CREATE':
            var sample_json = read(dataPath + 'spa_consumer_create.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'SPA_API_CONSUMER_UPDATE':
            var sample_json = read(dataPath + 'spa_consumer_update.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          case 'SPA_API_CONSUMER_RESTORE':
            var sample_json = read(dataPath + 'spa_consumer_restore.json');
            var merged = karate.merge(sample_json, cleaned);
            delete merged.event;
            break;
          default: karate.log('Event is unknown');
        }
        final_payloads.push(merged);
      }
      """

    # call the merge function to produce the new payloads from the sample payloads
    * karate.forEach(events, merge_payloads)
    And karate.log(final_payloads)

  @basket_test_data_generator
  Scenario: Basket Test data generator

    * def cassandraPath = 'classpath:/com/krogerqa/oneppc/common/cassandra-db.feature'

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

    * def set_linked_offer_upsert =
      """
      function(event) {
        var division = event.cpurKma;
        var linked_offer_cd = event.cpurCoupon;
        //Validate linked offer applied
        karate.call(cassandraPath + '@select_exist_local_price_linked_offer_details_lkp', {"division": division, "linked_offer_cd": linked_offer_cd});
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
        var cpn = event.emergencyPriceChanges[0].linkedOffer !== undefined ? "00100000" + event.emergencyPriceChanges[0].linkedOffer : null;
        var upc = event.emergencyPriceChanges[0].itemId !== undefined ? event.emergencyPriceChanges[0].itemId : find_gtin_from_previous_events_for_epc(events, cpn);
        //Get facility id
        var facility_id = karate.call(cassandraPath + '@select_dlt_facility_id_xref', {"division": division, "store": store}).facility_id
        //Validate event applied
        karate.call(cassandraPath + '@select_exist_store_price', {"facility_id": facility_id, "item_id": upc, "event": type});
      }
      """

    #Find gtin from previous events (UPSERT_PRICE_INFO, SPA_EPC_NETVALUE_CREATE, SPA_EPC_NETVALUE_MODIFY)
    * def find_gtin_from_previous_events_for_epc =
      """
      function(events, linked_offer) {
        //events is defined at scenario level
        if (events.length) {
          for (const event of events) {
            if ((event.eventHeader !== undefined && event.eventHeader.type == 'UPSERT_PRICE_INFO' && event.cpnNo == linked_offer) || (event.type !== undefined && event.type == 'SPA_EPC_NETVALUE_CREATE' || event.type == 'SPA_EPC_NETVALUE_MODIFY' && event.linkCode == linked_offer)) {
              return event.eventHeader.type == 'UPSERT_PRICE_INFO' ? event.upc : event.jsonPayload.itemId[0];
            } else {
              return '';
            }
          }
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
          karate.call('classpath:com/krogerqa/oneppc/regional/regular/features/delete_regional_regular.feature', event);
          return;
        }

        // Linked Offer
        if (isEventType('LINKED_OFFER_UPSERT_DETAILS')) {
          karate.call('classpath:/com/krogerqa/oneppc/posh/features/linked-offer-upsert-event.feature', event);
          set_linked_offer_upsert(event);
          return;
        }

        // Base Trailer Lookup
        if (isEventType('BASE_TRAILER_INSERT')) {
          karate.call(cassandraPath + '@insert_base_trailer_lkp', {
            trailer_item_id: event.trailer_item_id,
            base_item_id: event.base_item_id
          });
          return;
        }

        if (isEventType('BASE_TRAILER_DELETE')) {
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
    * karate.forEach(events, produce_events)

