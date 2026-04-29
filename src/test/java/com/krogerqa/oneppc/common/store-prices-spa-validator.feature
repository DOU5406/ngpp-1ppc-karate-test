Feature: one_ppc_store_prices validator for SPA_EPC_NETVALUE_CREATE, SPA_EPC_NETVALUE_MODIFY, and SPA_EPC_NETVALUE_RESTORE events

  # ═══════════════════════════════════════════════════════════════════════════
  # SERVICE PROCESSING PATHS (EpcDataService.processSpaSingleItemReactive)
  #
  # PATH A — CREATE or MODIFY with no existing price record:
  #   ▸ Fresh OnePpcStorePrice built; setNonEpcFields sets regular_* from SPA event.
  #   ▸ regular_expiration_ts = MAX_TS; epc_regular_expiration_ts = MAX_TS.
  #   ▸ setItemAttributesFromPayloadThenItemOrDefault: sets sell_by/order_by/unit_of_measure
  #     from item attributes (UPSERT_ITEM_ATTR). Does NOT set unit_factor_amt.
  #   ▸ If a prior price row exists: recall_flg and upc_type are copied from it.
  #   ▸ Equalized prices: null (unit_factor_amt not set for fresh rows).
  #   → Use: @validate_no_linked_offer or @validate_with_linked_offer.
  #
  # PATH B — MODIFY over existing price, no linked offer:
  #   ▸ epc_display_template_txt = "WhiteTag" — hardcoded in setRegularFieldsForPromoDelete,
  #     regardless of the existing record's label_cd.
  #   ▸ epc_regular_expiration_ts = currentPrice.regular_expiration_ts (preserved).
  #   ▸ epc_regular_equalized_*: computed from SPA price + existing unit_factor_amt/size/per.
  #   ▸ regular_* fields PRESERVED from existing record.
  #   ▸ clearPromoFieldsFromNonEpcFieldsSpa clears: loyalty_flg, promo_*/timestamps,
  #     linked_offer_cd, epc_type_txt, reduced_*, cents_off_amt, pct_off_vlu,
  #     buy_qty, get_qty, coupon_type_cd.
  #   ▸ Two-tier: if isTwoTier(currentPrice), clears two_tier_eligible_flag, label_cd,
  #     reference_nfor_cnt, reference_price_amt BEFORE processing.
  #   → For fresh/prior-SPA: @validate_no_linked_offer.
  #   → For prior UPSERT_PRICE_INFO: @validate_over_posh_no_linked_offer.
  #
  # PATH C — MODIFY over existing price, with linked offer:
  #   ▸ epc_display_template_txt: computed via calculateDisplayTemplate from existing
  #     label_cd (after two-tier clearing) + promo fields + referencePrice.
  #   ▸ epc_regular_expiration_ts = currentPrice.regular_expiration_ts (preserved).
  #   ▸ epc_regular_equalized_*: computed from SPA price + existing unit factors.
  #   ▸ regular_* fields PRESERVED from existing record.
  #   ▸ linked_offer_cd PRESERVED from existing record (MODIFY never updates it).
  #   ▸ epc_type_txt = "INSERT_LINKED_OFFER".
  #   → For fresh/prior-SPA: @validate_with_linked_offer.
  #   → For prior UPSERT_PRICE_INFO: @validate_over_posh_with_linked_offer.
  #
  # RESTORE — SPA_EPC_NETVALUE_RESTORE:
  #   ▸ setEpcFieldsToCurrentPrice(new EpcFields(), currentPrice) nulls ALL 18 EPC fields.
  #   ▸ epc_type_txt: NOT cleared — PRESERVED from prior SPA.
  #   ▸ All non-EPC fields PRESERVED from prior SPA state.
  #   → Use: @validate_restore.
  #
  # ALWAYS: setItemAttributesAtPriceToNull clears average_weight_per_unit_vlu,
  #   order_by_dsc, sell_by_dsc before every Cassandra save.
  #
  # JAVASCRIPT FUNCTIONS (defined in Background):
  #   calcEqualizedPrice  — replicates TransformationRulesService.getEqualizedPrice()
  #   calcDisplayTemplate — replicates TransformationRulesService.calculateDisplayTemplate()
  #   calcPromoPrice      — replicates PromoPrice.calculatePromoPrice() for all coupon types
  #   calcLinkedOfferCode — replicates SpaEventDataMapper.linkedOfferMapper()
  #   calcLoyaltyFlag     — returns "B" for BOGO coupon type, "null" otherwise
  #   calcPromoQtyLimit   — replicates TransformationRulesService.getPromoQuantityLimit()
  # ═══════════════════════════════════════════════════════════════════════════

  Background:
    * def parser = Java.type('com.krogerqa.oneppc.utils.DateUtility')
    # ── calcEqualizedPrice ───────────────────────────────────────────────────
    # Replicates TransformationRulesService.getEqualizedPrice() using Java BigDecimal.
    # Inputs: price (number|"null"), nFor (integer|null), unitFactor (number|"null"),
    #         unitSizeCd (single char|"null"), unitPerCd (single char|"null")
    # Returns: { amount: <number>|"null", denomination: <string>|"null", unit: <string>|"null" }
    # Returns NULL_RESULT when any required input is null/invalid (mirrors
    # isEqualizedPriceCalculationPossible guard in the service).
    * def calcEqualizedPrice =
      """
      function(price, nFor, unitFactor, unitSizeCd, unitPerCd) {
        var FACTOR_CODE_MAP = {
          'AB': '0.0625',      'AC': '0.03125',      'AG': '0.0625',
          'DE': '0.01',        'DF': '1',             'GC': '0.5',
          'DH': '0.02',        'AL': '0.029577048',   'CL': '0.943396226',
          'GL': '0.473933649', 'ML': '0.001',         'BA': '16',
          'CA': '32',          'CG': '2',             'ED': '100',
          'FD': '50',          'GA': '16',            'HD': '50'
        };
        var FACTOR_DESC_MAP = {
          'A': 'PER OUNCE',           'B': 'PER POUND',         'C': 'PER QUART',
          'D': 'PER EACH',            'E': 'PER 100 COUNT',     'F': 'PER SQUARE FEET',
          'G': 'PER PINT',            'H': 'PER 50 COUNT',      'I': 'PER USE',
          'J': 'PER BOX',             'K': 'PER COUNT',         'L': 'PER LITER',
          'M': 'PER MILLILITER',      'N': 'PER GALLON',        'O': 'PER MILLIGRAM',
          'P': 'PER PACK',            'Q': 'PER KILOGRAM',      'R': 'PER RECONSTITUTED OUNCE',
          'S': 'PER SQUARE YARD',     'T': 'PER FEET',          'U': 'PER GRAM',
          'V': 'PER INCH',            'W': 'PER FLUID OUNCE',   'X': 'PER PIECE',
          'Y': 'PER PAIR',            'Z': 'PER DOZEN'
        };
        var NULL_RESULT = { amount: 'null', denomination: 'null', unit: 'null' };

        var priceStr  = String(price);
        var factorStr = String(unitFactor);
        var sizeStr   = String(unitSizeCd);
        var perStr    = String(unitPerCd);

        if (priceStr  === 'null' || factorStr === 'null' ||
            sizeStr   === 'null' || sizeStr.length !== 1 ||
            perStr    === 'null' || perStr.length  !== 1) {
          return NULL_RESULT;
        }

        var BigDecimal   = Java.type('java.math.BigDecimal');
        var RoundingMode = Java.type('java.math.RoundingMode');
        var THRESHOLD    = new BigDecimal('0.999944');

        var bdPrice  = new BigDecimal(priceStr);
        var bdFactor = new BigDecimal(factorStr);

        var nforStr = String(nFor);
        var bdNFor  = (nforStr !== 'null' && nFor !== null && parseInt(nforStr) > 0)
                        ? new BigDecimal(nforStr) : null;

        // each = price / nFor (mirrors calculateRawEqualizedPriceAmt)
        var bdEach = (bdNFor !== null)
                       ? bdPrice.divide(bdNFor, 6, RoundingMode.HALF_UP)
                       : bdPrice;

        // factor from EqualizedPriceFactorCode enum (unitSize + unitPer key)
        var key          = (sizeStr + perStr).toUpperCase();
        var factorCode   = FACTOR_CODE_MAP[key];
        var bdFactorCode = (factorCode != null) ? new BigDecimal(factorCode) : BigDecimal.ONE;

        // raw = each / (unitFactor * factorCode)
        var denominator = bdFactor.multiply(bdFactorCode);
        var raw = (denominator.compareTo(BigDecimal.ZERO) !== 0)
                    ? bdEach.divide(denominator, 6, RoundingMode.HALF_UP)
                    : BigDecimal.ZERO;

        var unit = FACTOR_DESC_MAP[perStr.toUpperCase()] || 'null';

        // DOLLAR when raw > 0.999944, CENT otherwise (multiply by 100)
        if (THRESHOLD.compareTo(raw) < 0) {
          return {
            amount:       parseFloat(raw.setScale(2, RoundingMode.HALF_UP).toPlainString()),
            denomination: 'DOLLAR',
            unit:         unit
          };
        } else {
          return {
            amount:       parseFloat(raw.multiply(new BigDecimal('100')).setScale(2, RoundingMode.HALF_UP).toPlainString()),
            denomination: 'CENT',
            unit:         unit
          };
        }
      }
      """

    # ── calcDisplayTemplate ──────────────────────────────────────────────────
    # Replicates TransformationRulesService.calculateDisplayTemplate().
    # Inputs: loyaltyFlag (string|"null"), labelCd (string|"null"),
    #         promoNFor (integer|null), promoPrice (number|null),
    #         referencePrice (number|"null")
    # Returns: template string ("WhiteTag", "YellowTag", "BOGO", "BOGO-1",
    #          "PriceDrop", "NewItem", or DisplayTemplate enum label)
    * def calcDisplayTemplate =
      """
      function(loyaltyFlag, labelCd, promoNFor, promoPrice, referencePrice) {
        var DISPLAY_TEMPLATE_MAP = {
          'EDLP': 'EveryDayLowPrice', 'ELOA': 'LowPrice',          'CLOS': 'CloseOut',
          'PFS1': 'YellowTag',        'ADVT': 'YellowTag',          'WQTE': 'MustBuy',
          'WQTY': 'MustBuy',          'NEWI': 'NewItem',            'DYWT': 'WhiteTag',
          'DYYT': 'YellowTag',        'DNLP': 'NewLowPrice',        'DYBM': 'BOGO-1',
          'DYB':  'BOGO',             'DYNLWT': 'NewLowPriceWhiteTag',
          'DYNLYT': 'NewLowPriceYellowTag'
        };

        var loyaltyStr  = String(loyaltyFlag);
        var labelStr    = String(labelCd);
        var hasPromo    = (promoPrice !== null && String(promoPrice) !== 'null');
        var hasRefPrice = (referencePrice !== null && String(referencePrice) !== 'null');

        // Step 1: BOGO loyalty flag (hasBogoLoyaltyFlag)
        if (loyaltyStr.toUpperCase() === 'B') {
          var nforInt = (promoNFor !== null && String(promoNFor) !== 'null')
                          ? parseInt(String(promoNFor)) : 1;
          return (nforInt > 1) ? 'BOGO-1' : 'BOGO';
        }

        // Step 2: isKnownLabelCode — TWTR, enum, N###, R### patterns
        var hasLabel = (labelStr !== 'null' && labelStr.trim().length > 0);
        if (hasLabel) {
          if (labelStr.toUpperCase() === 'TWTR') {
            return hasRefPrice ? 'PriceDrop' : 'WhiteTag';
          }
          var enumResult = DISPLAY_TEMPLATE_MAP[labelStr.toUpperCase()];
          if (enumResult !== undefined) return enumResult;
          var fc = labelStr.charAt(0); var rest3 = labelStr.substring(1);
          var isDigits3 = (rest3.length === 3 && rest3 >= '000' && rest3 <= '999'
                           && rest3.charCodeAt(0) >= 48 && rest3.charCodeAt(0) <= 57
                           && rest3.charCodeAt(1) >= 48 && rest3.charCodeAt(1) <= 57
                           && rest3.charCodeAt(2) >= 48 && rest3.charCodeAt(2) <= 57);
          if ((fc === 'N' || fc === 'n') && isDigits3) return 'NewItem';  // N + 3 digits
          if ((fc === 'R' || fc === 'r') && isDigits3) return 'WhiteTag'; // R + 3 digits
          return 'WhiteTag';                                    // other known patterns
        }

        // Step 3: no known label → depends on promo price presence
        return hasPromo ? 'YellowTag' : 'WhiteTag';
      }
      """

    # ── calcPromoPrice ───────────────────────────────────────────────────────
    # Replicates PromoPrice.calculatePromoPrice() for all coupon types (N/P/C/B).
    # Inputs: lkpRow        — local_price_linked_offer_details_lkp Cassandra row
    #         regularPrice  — epc_regular_price_amt (SPA event price)
    #         regularNFor   — epc_regular_nfor_cnt  (SPA event nfor)
    #         sellBy        — sell_by_dsc in the price object at calculation time
    #                         (from UPSERT_ITEM_ATTR for PATH A; from POSH record for PATH C;
    #                          "null" for MODIFY over prior SPA that cleared it)
    #         orderBy       — order_by_dsc (same source as sellBy)
    #         avgWeight     — average_weight_per_unit_vlu (for weight-based items; "null" otherwise)
    # Returns: { price, nfor, rawNFor } where
    #   price    — epc_promo_price_amt       (JS number or null)
    #   nfor     — epc_promo_nfor_cnt        (transformNFor applied; JS integer or null)
    #   rawNFor  — raw nFor before transform (used as input to calcEqualizedPrice)
    # Note: weight-based BOGO sets price = regularPrice per recalculatePromoFields line 748-750.
    * def calcPromoPrice =
      """
      function(lkpRow, regularPrice, regularNFor, sellBy, orderBy, avgWeight) {
        var BigDecimal   = Java.type('java.math.BigDecimal');
        var RoundingMode = Java.type('java.math.RoundingMode');
        var NULL_RESULT  = { price: null, nfor: null, rawNFor: null };

        var couponType = String(lkpRow.coupon_type_cd).toUpperCase();
        var bdRegPrice = new BigDecimal(String(regularPrice));
        var nforVal    = (regularNFor !== null && String(regularNFor) !== 'null')
                           ? parseInt(String(regularNFor)) : 1;
        var bdNFor     = new BigDecimal(String(nforVal));

        // isOrderByUnitSellByWeight: orderBy == "unit" AND sellBy == "weight"
        var isWeightBased = (String(orderBy).toLowerCase() === 'unit' &&
                             String(sellBy).toLowerCase()  === 'weight');
        var bdAvgWeight   = (avgWeight !== null && String(avgWeight) !== 'null')
                              ? new BigDecimal(String(avgWeight)) : BigDecimal.ONE;

        // RegularPrice.calculateUnitPrice(scale)
        function unitPrice(scale) {
          return isWeightBased
            ? bdRegPrice.multiply(bdAvgWeight).setScale(scale, RoundingMode.HALF_UP)
            : bdRegPrice.divide(bdNFor, scale, RoundingMode.HALF_UP);
        }

        // transformNFor(nFor, price): if nFor != null return nFor; if price != null return 1; else null
        function transformNFor(nFor, price) {
          if (nFor !== null) return nFor;
          if (price !== null) return 1;
          return null;
        }

        // NET VALUE (N) — direct pass-through of reduced_price_amt / reduced_qty_cnt
        if (couponType === 'N') {
          var rp = lkpRow.reduced_price_amt;
          var rq = lkpRow.reduced_qty_cnt;
          if (rp === null || rq === null) return NULL_RESULT;
          var rawNFor  = parseInt(String(rq));
          var bdRp     = new BigDecimal(String(Number(rp)));
          var fp       = parseFloat(bdRp.toPlainString());
          return { price: fp, nfor: transformNFor(rawNFor, fp), rawNFor: rawNFor };
        }

        // PERCENT OFF (P)
        if (couponType === 'P') {
          var pct = lkpRow.pct_off_vlu;
          if (pct === null || String(pct) === 'null') return NULL_RESULT;
          var bdPct = new BigDecimal(String(pct));
          // PromoPriceBuilder normalizes: if pct > 1 → divide by 100
          if (bdPct.compareTo(BigDecimal.ONE) > 0) {
            bdPct = bdPct.divide(new BigDecimal('100'), 5, RoundingMode.HALF_UP);
          }
          var promoAmt = isWeightBased
            ? bdRegPrice.subtract(bdRegPrice.multiply(bdPct)).setScale(2, RoundingMode.DOWN)
            : unitPrice(5).multiply(BigDecimal.ONE.subtract(bdPct)).multiply(bdNFor).setScale(2, RoundingMode.DOWN);
          if (promoAmt.compareTo(BigDecimal.ZERO) < 0) {
            return { price: 0.00, nfor: 1, rawNFor: 1 };
          }
          var fp = parseFloat(promoAmt.toPlainString());
          return { price: fp, nfor: transformNFor(nforVal, fp), rawNFor: nforVal };
        }

        // CENTS OFF (C)
        if (couponType === 'C') {
          var cents = lkpRow.cents_off_amt;
          if (cents === null || String(cents) === 'null') return NULL_RESULT;
          var bdCents  = new BigDecimal(String(cents));
          var promoAmt = isWeightBased
            ? bdRegPrice.subtract(bdCents)
            : unitPrice(5).subtract(bdCents).multiply(bdNFor).setScale(2, RoundingMode.HALF_UP);
          if (promoAmt.compareTo(BigDecimal.ZERO) < 0) {
            return { price: 0.00, nfor: null, rawNFor: null };
          }
          var fp = parseFloat(promoAmt.toPlainString());
          return { price: fp, nfor: transformNFor(nforVal, fp), rawNFor: nforVal };
        }

        // BOGO — Buy X Get 1 (B)
        if (couponType === 'B') {
          var buyQty = lkpRow.buy_qty;
          if (buyQty === null || parseInt(String(buyQty)) === 0) return NULL_RESULT;
          var buyQtyInt = parseInt(String(buyQty));
          var bdBuyQty  = new BigDecimal(String(buyQtyInt));
          var rawNFor   = buyQtyInt + 1;
          var promoAmt  = isWeightBased
            ? bdRegPrice.divide(bdNFor, 2, RoundingMode.HALF_UP).multiply(bdBuyQty)
            : unitPrice(5).multiply(bdBuyQty).setScale(2, RoundingMode.HALF_UP);
          // Weight-based BOGO override: recalculatePromoFields line 748-750 sets
          // epc_promo_price_amt = epc_regular_price_amt
          var fp = isWeightBased
            ? parseFloat(bdRegPrice.toPlainString())
            : parseFloat(promoAmt.toPlainString());
          return { price: fp, nfor: transformNFor(rawNFor, fp), rawNFor: rawNFor };
        }

        return NULL_RESULT;
      }
      """

    # ── calcLinkedOfferCode ──────────────────────────────────────────────────
    # Replicates SpaEventDataMapper.linkedOfferMapper().
    # Prepends "00" prefix if code is shorter than 13 digits; passes through if already 13.
    # Returns the 13-digit NS1 code, or "null" (string) for empty/zero/null codes.
    * def calcLinkedOfferCode =
      """
      function(rawCode) {
        var code = String(rawCode);
        if (code === 'null' || code === '' || code === '0') return 'null';
        if (code.length === 13) return code;
        return '00' + code;
      }
      """

    # ── calcLoyaltyFlag ──────────────────────────────────────────────────────
    # Returns "B" for BOGO coupon type (coupon_type_cd == "B"); "null" for all others.
    * def calcLoyaltyFlag =
      """
      function(couponType) {
        return (String(couponType).toUpperCase() === 'B') ? 'B' : 'null';
      }
      """

    # ── calcPromoQtyLimit ────────────────────────────────────────────────────
    # Replicates TransformationRulesService.getPromoQuantityLimit().
    # Returns "null" when: promoPrice is null, OR poshLimit is null, OR poshLimit < 1.
    # poshPromoQtyLimit: the promo_quantity_limit_vlu from the POSH (currentPrice) record.
    * def calcPromoQtyLimit =
      """
      function(poshPromoQtyLimit, promoPrice) {
        if (promoPrice === null) return 'null';
        var pqlStr = String(poshPromoQtyLimit);
        if (pqlStr === 'null' || poshPromoQtyLimit === null) return 'null';
        var BigDecimal = Java.type('java.math.BigDecimal');
        return (new BigDecimal(pqlStr).compareTo(BigDecimal.ONE) < 0)
                 ? 'null'
                 : parseFloat(pqlStr);
      }
      """


  # ───────────────────────────────────────────────────────────────────────────
  # @validate_no_linked_offer
  # Fresh SPA row (PATH A: CREATE / MODIFY-no-prior) or PATH B (MODIFY over a
  # prior SPA record), no linked offer. POSH-originated columns are null —
  # the row is fresh or the prior row was itself a SPA event with no POSH data.
  # epc_regular_expiration_ts = regular_expiration_ts (service preserves or sets MAX_TS).
  # All equalized prices computed from unit_factor_amt/size_cd/per_cd (null → null).
  #
  # Required params:
  #   store_prices_row          — Cassandra row fetched after event
  #   upc                       — expected item_id
  #   type                      — event type string (e.g. "SPA_EPC_NETVALUE_CREATE")
  #   parser                    — Java.type('com.krogerqa.oneppc.utils.DateUtility')
  #   epc_regular_price         — SPA event price (epc_regular_price_amt)
  #   epc_regular_nfor          — SPA event nfor  (epc_regular_nfor_cnt)
  #   spa_effective_date        — SPA event timestamp
  #   regular_price             — regular_price_amt (= SPA price for PATH A; preserved for PATH B)
  #   regular_nfor              — regular_nfor_cnt
  #   regular_effective_ts      — (= spa_effective_date for PATH A; preserved for PATH B)
  #   regular_expiration_ts     — "9999-12-31T00:00:00Z" for PATH A; preserved for PATH B
  #   unit_factor_amt           — "null" for fresh rows (Section 6 assertion + equalized input)
  #   unit_size_cd              — "null" for fresh rows
  #   unit_per_cd               — "null" for fresh rows
  #   unit_of_measure           — "null" unless UPSERT_ITEM_ATTR provided unit data
  #   upc_type                  — "null" if no prior price; inherited from prior row otherwise
  #   recall_flg                — "null" if no prior price; inherited from prior row otherwise
  #   operator_id               — value from SPA event payload (operatorId field); set for both
  #                               fresh rows (via builder) and existing rows (via setter)
  # ───────────────────────────────────────────────────────────────────────────
  @validate_no_linked_offer
  Scenario: validate store_prices fields for SPA event with no linked offer

    # ── Computed values ────────────────────────────────────────────────────────
    * def reg_eq = calcEqualizedPrice(epc_regular_price, epc_regular_nfor, unit_factor_amt, unit_size_cd, unit_per_cd)

    # ── Primary identity ──────────────────────────────────────────────────────
    Then match store_prices_row.item_id == upc

    # ── Section 10 — Metadata ─────────────────────────────────────────────────
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.source_cd == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.operator_id == operator_id

    # ── Section 4 — EPC regular price ────────────────────────────────────────
    And match store_prices_row.epc_regular_price_amt == epc_regular_price
    And match store_prices_row.epc_regular_nfor_cnt == epc_regular_nfor
    And match store_prices_row.epc_regular_effective_ts == spa_effective_date
    # epc_regular_expiration_ts = currentPrice.regular_expiration_ts (preserved or MAX_TS)
    And match store_prices_row.epc_regular_expiration_ts == regular_expiration_ts
    And match store_prices_row.epc_regular_equalized_price_amt == reg_eq.amount
    And match store_prices_row.epc_regular_equalized_price_denomination == reg_eq.denomination
    And match store_prices_row.epc_regular_equalized_price_unit == reg_eq.unit

    # ── Section 8 — Display / template ───────────────────────────────────────
    # Fresh row: no label_cd, no promo → calculateDisplayTemplate → "WhiteTag".
    # PATH B over prior SPA: setRegularFieldsForPromoDelete hardcodes "WhiteTag".
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    And match store_prices_row.epc_type_txt == "null"
    And match store_prices_row.display_template_txt == "null"

    # ── Section 7 — EPC linked offer / loyalty (all null — no linked offer) ──
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    # linked_offer_cd: null for PATH A-no-offer; cleared by clearPromoFieldsFromNonEpcFieldsSpa on PATH B.
    And match store_prices_row.linked_offer_cd == "null"
    And match store_prices_row.coupon_type_cd == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.pct_off_vlu == "null"
    And match store_prices_row.cents_off_amt == "null"
    And match store_prices_row.reduced_price_amt == "null"
    And match store_prices_row.reduced_qty_cnt == "null"
    And match store_prices_row.loyalty_flg == "null"

    # ── Section 5 — EPC promo price (all null — no linked offer) ─────────────
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"

    # ── Section 2 — Non-EPC regular price ────────────────────────────────────
    And match store_prices_row.regular_price_amt == regular_price
    And match store_prices_row.regular_nfor_cnt == regular_nfor
    And match store_prices_row.regular_effective_ts == regular_effective_ts
    And match store_prices_row.regular_expiration_ts == regular_expiration_ts
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"

    # ── Section 3 — Non-EPC promo (all null — no linked offer) ───────────────
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_effective_ts == "null"
    And match store_prices_row.promo_expiration_ts == "null"
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"

    # ── Real-time price adjustment ────────────────────────────────────────────
    And match store_prices_row.real_time_price_adjustment_effective_ts == spa_effective_date
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "9999-12-31T00:00:00Z"

    # ── Recall / UPC type ────────────────────────────────────────────────────
    And match store_prices_row.recall_flg == recall_flg
    And match store_prices_row.upc_type == upc_type

    # ── Two-tier / label / reference — null on fresh SPA rows ─────────────────
    And match store_prices_row.two_tier_eligible_flag == "null"
    And match store_prices_row.label_cd == "null"
    And match store_prices_row.reference_price_amt == "null"

    # ── Section 9 — Item attribute fields ────────────────────────────────────
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.unit_of_measure == unit_of_measure

    # ── Section 6 — POS unit-pricing inputs (null for fresh SPA rows) ─────────
    And match store_prices_row.unit_factor_amt == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.unit_per_cd == "null"

    # ── Section 13 — Never set by SPA on fresh rows ───────────────────────────
    And match store_prices_row.electronic_article_surveillance_cd == "null"
    And match store_prices_row.women_infant_child_flg == "null"
    And match store_prices_row.fee_links_cd == "null"
    And match store_prices_row.price_required_flg == "null"
    And match store_prices_row.quantity_required_flg == "null"
    And match store_prices_row.tare_weight_cd == "null"
    And match store_prices_row.restricted_sale_item_cd == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.fsa_flg == "null"
    And match store_prices_row.e_vic_flag == "null"

    # ── Fields not in codebase ────────────────────────────────────────────────
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.regular_default_description == "null"
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"


  # ───────────────────────────────────────────────────────────────────────────
  # @validate_with_linked_offer
  # Fresh SPA row (PATH A: CREATE / MODIFY-no-prior with offer) or
  # PATH C (MODIFY over prior SPA record with linked offer), no prior POSH data.
  # All EPC promo fields, display template, loyalty flag, linked offer code,
  # and equalized prices are computed internally from the provided inputs.
  # Also covers BOGO (coupon_type_cd = "B"): epc_loyalty_flg = "B",
  # epc_display_template_txt = "BOGO" (nFor≤1) or "BOGO-1" (nFor>1).
  #
  # Required params:
  #   store_prices_row          — Cassandra row fetched after event
  #   upc, type, parser
  #   epc_regular_price         — SPA event price
  #   epc_regular_nfor          — SPA event nfor
  #   spa_effective_date        — SPA event timestamp
  #   regular_price, regular_nfor, regular_effective_ts, regular_expiration_ts
  #   unit_factor_amt, unit_size_cd, unit_per_cd  — Section 6 + equalized price inputs
  #                                                 (pass "null" for fresh rows)
  #   unit_of_measure           — from CORP item attributes API for PATH A; "null" if not available
  #   upc_type                  — "null" if no prior price; inherited from prior row otherwise
  #                               (prior SPA rows never set upc_type, so inherited value is "null")
  #   recall_flg                — "null" if no prior price; inherited from prior row otherwise
  #   epc_linked_offer_cd       — raw link code from SPA event (may be <13 digits);
  #                               calcLinkedOfferCode prepends "00" if shorter than 13 digits
  #   linked_offer_cd           — expected value in linked_offer_cd column:
  #                               offer NS1 code for PATH A-CREATE;
  #                               PRESERVED from existing for PATH C (often "null")
  #   linked_offer_details_lkp_row — row from local_price_linked_offer_details_lkp
  #   sell_by                   — sell_by_dsc in the price object at calculation time
  #                               (from UPSERT_ITEM_ATTR for PATH A; "null" for PATH C
  #                               over prior SPA whose sell_by was cleared)
  #   order_by                  — order_by_dsc (same source as sell_by)
  #   avg_weight                — average_weight_per_unit_vlu (for weight items; "null" otherwise)
  #   label_cd                  — "null" for fresh rows (for display template calculation)
  #   reference_price_amt       — "null" for fresh rows (for TWTR display template case)
  #   posh_promo_qty_limit      — "null" for fresh rows (for epc_promo_quantity_limit_vlu)
  #   operator_id               — value from SPA event payload; set for both fresh and
  #                               existing rows (builder path for fresh; setter for existing)
  # ───────────────────────────────────────────────────────────────────────────
  @validate_with_linked_offer
  Scenario: validate store_prices fields for SPA event with linked offer

    # ── Computed values ────────────────────────────────────────────────────────
    * def promo      = calcPromoPrice(linked_offer_details_lkp_row, epc_regular_price, epc_regular_nfor, sell_by, order_by, avg_weight)
    * def epc_loyalty = calcLoyaltyFlag(linked_offer_details_lkp_row.coupon_type_cd)
    * def epc_disp_tmpl = calcDisplayTemplate(epc_loyalty, label_cd, promo.nfor, promo.price, reference_price_amt)
    * def reg_eq     = calcEqualizedPrice(epc_regular_price, epc_regular_nfor, unit_factor_amt, unit_size_cd, unit_per_cd)
    * def promo_eq   = calcEqualizedPrice(promo.price, promo.rawNFor, unit_factor_amt, unit_size_cd, unit_per_cd)
    * def promo_qty_limit = calcPromoQtyLimit(posh_promo_qty_limit, promo.price)

    # ── Primary identity ──────────────────────────────────────────────────────
    Then match store_prices_row.item_id == upc

    # ── Section 10 — Metadata ─────────────────────────────────────────────────
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.source_cd == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.operator_id == operator_id

    # ── Section 4 — EPC regular price ────────────────────────────────────────
    And match store_prices_row.epc_regular_price_amt == epc_regular_price
    And match store_prices_row.epc_regular_nfor_cnt == epc_regular_nfor
    And match store_prices_row.epc_regular_effective_ts == spa_effective_date
    And match store_prices_row.epc_regular_expiration_ts == regular_expiration_ts
    And match store_prices_row.epc_regular_equalized_price_amt == reg_eq.amount
    And match store_prices_row.epc_regular_equalized_price_denomination == reg_eq.denomination
    And match store_prices_row.epc_regular_equalized_price_unit == reg_eq.unit

    # ── Section 8 — Display / template ───────────────────────────────────────
    And match store_prices_row.epc_display_template_txt == epc_disp_tmpl
    And match store_prices_row.epc_type_txt == "INSERT_LINKED_OFFER"
    And match store_prices_row.display_template_txt == "null"

    # ── Section 7 — EPC linked offer / loyalty ────────────────────────────────
    And match store_prices_row.epc_linked_offer_cd == epc_linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == epc_loyalty
    # linked_offer_cd: set to offer code on PATH A-CREATE; PRESERVED on PATH C.
    And match store_prices_row.linked_offer_cd == linked_offer_cd
    And match store_prices_row.coupon_type_cd == linked_offer_details_lkp_row.coupon_type_cd
    And match store_prices_row.buy_qty == linked_offer_details_lkp_row.buy_qty == null ? "null" : linked_offer_details_lkp_row.buy_qty
    And match store_prices_row.get_qty == linked_offer_details_lkp_row.get_qty == null ? "null" : linked_offer_details_lkp_row.get_qty
    And match store_prices_row.pct_off_vlu == linked_offer_details_lkp_row.pct_off_vlu
    And match store_prices_row.cents_off_amt == linked_offer_details_lkp_row.cents_off_amt == null ? "null" : linked_offer_details_lkp_row.cents_off_amt
    And match store_prices_row.reduced_price_amt == linked_offer_details_lkp_row.reduced_price_amt
    And match store_prices_row.reduced_qty_cnt == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.loyalty_flg == "null"

    # ── Section 5 — EPC promo price ───────────────────────────────────────────
    And match store_prices_row.epc_promo_price_amt == promo.price
    And match store_prices_row.epc_promo_nfor_cnt == promo.nfor
    And match store_prices_row.epc_promo_effective_ts == spa_effective_date
    And match store_prices_row.epc_promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.epc_promo_equalized_price_amt == promo_eq.amount
    And match store_prices_row.epc_promo_equalized_price_denomination == promo_eq.denomination
    And match store_prices_row.epc_promo_equalized_price_unit == promo_eq.unit
    And match store_prices_row.epc_promo_quantity_limit_vlu == promo_qty_limit

    # ── Section 2 — Non-EPC regular price ────────────────────────────────────
    And match store_prices_row.regular_price_amt == regular_price
    And match store_prices_row.regular_nfor_cnt == regular_nfor
    And match store_prices_row.regular_effective_ts == regular_effective_ts
    And match store_prices_row.regular_expiration_ts == regular_expiration_ts
    And match store_prices_row.regular_equalized_price_amt == "null"
    And match store_prices_row.regular_equalized_price_denomination == "null"
    And match store_prices_row.regular_equalized_price_unit == "null"
    And match store_prices_row.regular_equivalized_unit_price == "null"

    # ── Section 3 — Non-EPC promo (timestamps set from SPA event + lookup) ────
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_effective_ts == spa_effective_date
    And match store_prices_row.promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"

    # ── Real-time price adjustment ────────────────────────────────────────────
    And match store_prices_row.real_time_price_adjustment_effective_ts == spa_effective_date
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "9999-12-31T00:00:00Z"

    # ── Recall / UPC type ────────────────────────────────────────────────────
    And match store_prices_row.recall_flg == recall_flg
    And match store_prices_row.upc_type == upc_type

    # ── Two-tier / label / reference — null on fresh SPA rows ─────────────────
    And match store_prices_row.two_tier_eligible_flag == "null"
    And match store_prices_row.label_cd == "null"
    And match store_prices_row.reference_price_amt == "null"

    # ── Section 9 — Item attribute fields ────────────────────────────────────
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.unit_of_measure == unit_of_measure

    # ── Section 6 — POS unit-pricing inputs (null for fresh SPA rows) ─────────
    And match store_prices_row.unit_factor_amt == "null"
    And match store_prices_row.unit_size_cd == "null"
    And match store_prices_row.unit_per_cd == "null"

    # ── Section 13 — Never set by SPA on fresh rows ───────────────────────────
    And match store_prices_row.electronic_article_surveillance_cd == "null"
    And match store_prices_row.women_infant_child_flg == "null"
    And match store_prices_row.fee_links_cd == "null"
    And match store_prices_row.price_required_flg == "null"
    And match store_prices_row.quantity_required_flg == "null"
    And match store_prices_row.tare_weight_cd == "null"
    And match store_prices_row.restricted_sale_item_cd == "null"
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.fsa_flg == "null"
    And match store_prices_row.e_vic_flag == "null"

    # ── Fields not in codebase ────────────────────────────────────────────────
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.regular_default_description == "null"
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"


  # ───────────────────────────────────────────────────────────────────────────
  # @validate_over_posh_no_linked_offer
  # MODIFY (PATH B) over an existing UPSERT_PRICE_INFO row, no linked offer.
  # epc_display_template_txt is always "WhiteTag" (setRegularFieldsForPromoDelete hardcodes it).
  # epc_regular_expiration_ts = currentPrice.regular_expiration_ts (typically "null" for POSH).
  # All equalized prices computed from unit_factor_amt/size_cd/per_cd (POSH unit-pricing data).
  # POSH-originated fields not explicitly cleared/set are preserved — pass their expected values.
  # Two-tier fields (two_tier_eligible_flag, label_cd, reference_nfor_cnt, reference_price_amt)
  # are cleared if isTwoTier(currentPrice) [two_tier_eligible_flag="Y" AND reference_price != null];
  # otherwise preserved. Pass the post-processing expected value for each.
  #
  # Required params:
  #   store_prices_row, upc, type, parser
  #   epc_regular_price, epc_regular_nfor, spa_effective_date
  #   regular_price, regular_nfor, regular_effective_ts, regular_expiration_ts
  #   unit_factor_amt, unit_size_cd, unit_per_cd      — POSH unit-pricing (Section 6 + equalized)
  #   two_tier_eligible_flag, label_cd, reference_price_amt, reference_nfor_cnt
  #   display_template_txt                             — preserved from POSH
  #   electronic_article_surveillance_cd, fee_links_cd, fsa_flg
  #   price_required_flg, quantity_required_flg, restricted_sale_item_cd
  #   tare_weight_cd, women_infant_child_flg
  #   upc_type, recall_flg, unit_of_measure
  #   operator_id               — value from SPA event payload; overwrites whatever POSH had
  # ───────────────────────────────────────────────────────────────────────────
  @validate_over_posh_no_linked_offer
  Scenario: validate store_prices fields for SPA MODIFY over existing POSH record, no linked offer

    # ── Computed values ────────────────────────────────────────────────────────
    * def epc_reg_eq = calcEqualizedPrice(epc_regular_price, epc_regular_nfor, unit_factor_amt, unit_size_cd, unit_per_cd)
    * def reg_eq     = calcEqualizedPrice(regular_price, regular_nfor, unit_factor_amt, unit_size_cd, unit_per_cd)

    # ── Primary identity ──────────────────────────────────────────────────────
    Then match store_prices_row.item_id == upc

    # ── Section 10 — Metadata ─────────────────────────────────────────────────
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.source_cd == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.operator_id == operator_id

    # ── Section 4 — EPC regular price (set from SPA event) ───────────────────
    And match store_prices_row.epc_regular_price_amt == epc_regular_price
    And match store_prices_row.epc_regular_nfor_cnt == epc_regular_nfor
    And match store_prices_row.epc_regular_effective_ts == spa_effective_date
    # epc_regular_expiration_ts = currentPrice.regular_expiration_ts (POSH rows are typically null)
    And match store_prices_row.epc_regular_expiration_ts == regular_expiration_ts
    And match store_prices_row.epc_regular_equalized_price_amt == epc_reg_eq.amount
    And match store_prices_row.epc_regular_equalized_price_denomination == epc_reg_eq.denomination
    And match store_prices_row.epc_regular_equalized_price_unit == epc_reg_eq.unit

    # ── Section 8 — Display / template ───────────────────────────────────────
    # setRegularFieldsForPromoDelete hardcodes "WhiteTag" regardless of POSH label_cd.
    And match store_prices_row.epc_display_template_txt == "WhiteTag"
    # clearPromoFieldsFromNonEpcFieldsSpa clears epc_type_txt.
    And match store_prices_row.epc_type_txt == "null"
    # display_template_txt: preserved from POSH (e.g. "WhiteTag", "PriceDrop").
    And match store_prices_row.display_template_txt == display_template_txt

    # ── Section 7 — EPC linked offer / loyalty ────────────────────────────────
    # clearPromoFieldsFromNonEpcFieldsSpa explicitly nulls all of these.
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"
    And match store_prices_row.linked_offer_cd == "null"
    And match store_prices_row.coupon_type_cd == "null"
    And match store_prices_row.buy_qty == "null"
    And match store_prices_row.get_qty == "null"
    And match store_prices_row.pct_off_vlu == "null"
    And match store_prices_row.cents_off_amt == "null"
    And match store_prices_row.reduced_price_amt == "null"
    And match store_prices_row.reduced_qty_cnt == "null"
    And match store_prices_row.loyalty_flg == "null"

    # ── Section 5 — EPC promo price (all null — no linked offer) ─────────────
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"

    # ── Section 2 — Non-EPC regular price (PRESERVED from POSH record) ────────
    And match store_prices_row.regular_price_amt == regular_price
    And match store_prices_row.regular_nfor_cnt == regular_nfor
    And match store_prices_row.regular_effective_ts == regular_effective_ts
    And match store_prices_row.regular_expiration_ts == regular_expiration_ts
    And match store_prices_row.regular_equalized_price_amt == reg_eq.amount
    And match store_prices_row.regular_equalized_price_denomination == reg_eq.denomination
    And match store_prices_row.regular_equalized_price_unit == reg_eq.unit
    And match store_prices_row.regular_equivalized_unit_price == "null"

    # ── Section 3 — Non-EPC promo (cleared by clearPromoFieldsFromNonEpcFieldsSpa) ──
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_effective_ts == "null"
    And match store_prices_row.promo_expiration_ts == "null"
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"

    # ── Real-time price adjustment ────────────────────────────────────────────
    And match store_prices_row.real_time_price_adjustment_effective_ts == spa_effective_date
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "9999-12-31T00:00:00Z"

    # ── Two-tier / label / reference (cleared or preserved from POSH) ─────────
    And match store_prices_row.two_tier_eligible_flag == two_tier_eligible_flag
    And match store_prices_row.label_cd == label_cd
    And match store_prices_row.reference_price_amt == reference_price_amt == 0 ? "null" : reference_price_amt
    And match store_prices_row.reference_nfor_cnt == reference_nfor_cnt

    # ── Recall / UPC type (preserved from POSH record) ────────────────────────
    And match store_prices_row.recall_flg == recall_flg
    And match store_prices_row.upc_type == upc_type

    # ── Section 9 — Item attribute fields ────────────────────────────────────
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.unit_of_measure == unit_of_measure

    # ── Section 6 — POS unit-pricing inputs (preserved from POSH record) ──────
    And match store_prices_row.unit_factor_amt == unit_factor_amt
    And match store_prices_row.unit_size_cd == unit_size_cd
    And match store_prices_row.unit_per_cd == unit_per_cd

    # ── Section 13 — POSH-preserved fields ────────────────────────────────────
    And match store_prices_row.electronic_article_surveillance_cd == electronic_article_surveillance_cd
    And match store_prices_row.women_infant_child_flg == women_infant_child_flg
    And match store_prices_row.fee_links_cd == fee_links_cd
    And match store_prices_row.price_required_flg == price_required_flg
    And match store_prices_row.quantity_required_flg == quantity_required_flg
    And match store_prices_row.tare_weight_cd == tare_weight_cd
    And match store_prices_row.restricted_sale_item_cd == restricted_sale_item_cd
    And match store_prices_row.fsa_flg == fsa_flg
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.e_vic_flag == "null"

    # ── Fields not in codebase ────────────────────────────────────────────────
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.regular_default_description == "null"
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"


  # ───────────────────────────────────────────────────────────────────────────
  # @validate_over_posh_with_linked_offer
  # MODIFY (PATH C) over an existing UPSERT_PRICE_INFO row, with linked offer.
  # All EPC promo fields, display template, loyalty flag, linked offer code,
  # and equalized prices are computed internally.
  # epc_display_template_txt: computed via calcDisplayTemplate from post-two-tier-clearing
  # label_cd + promo fields + reference_price_amt.
  # epc_promo_quantity_limit_vlu: computed from posh_promo_qty_limit via calcPromoQtyLimit.
  # linked_offer_cd: PRESERVED from POSH — pass as expected_linked_offer_cd.
  #
  # Required params:
  #   store_prices_row, upc, type, parser
  #   epc_regular_price, epc_regular_nfor, spa_effective_date
  #   regular_price, regular_nfor, regular_effective_ts, regular_expiration_ts
  #   unit_factor_amt, unit_size_cd, unit_per_cd      — POSH unit-pricing (Section 6 + equalized)
  #   raw_link_code             — raw link code from SPA event
  #   expected_linked_offer_cd  — value preserved in linked_offer_cd column (from POSH)
  #   linked_offer_details_lkp_row
  #   sell_by                   — sell_by_dsc in POSH record at time of SPA processing
  #   order_by                  — order_by_dsc in POSH record at time of SPA processing
  #   avg_weight                — average_weight_per_unit_vlu in POSH (for weight items; "null")
  #   posh_promo_qty_limit      — promo_quantity_limit_vlu from the POSH currentPrice record
  #   two_tier_eligible_flag, label_cd, reference_price_amt, reference_nfor_cnt
  #                               (post-two-tier-clearing values; pass "null" if cleared)
  #   display_template_txt                             — preserved from POSH
  #   electronic_article_surveillance_cd, fee_links_cd, fsa_flg
  #   price_required_flg, quantity_required_flg, restricted_sale_item_cd
  #   tare_weight_cd, women_infant_child_flg
  #   upc_type, recall_flg, unit_of_measure
  #   operator_id               — value from SPA event payload; overwrites whatever POSH had
  # ───────────────────────────────────────────────────────────────────────────
  @validate_over_posh_with_linked_offer
  Scenario: validate store_prices fields for SPA MODIFY over existing POSH record, with linked offer

    # ── Computed values ────────────────────────────────────────────────────────
    And def promo      = calcPromoPrice(linked_offer_details_lkp_row, epc_regular_price, epc_regular_nfor, sell_by, order_by, avg_weight)
    * def epc_loyalty = calcLoyaltyFlag(linked_offer_details_lkp_row.coupon_type_cd)
    # Display template uses post-two-tier label_cd and reference_price_amt
    * def epc_disp_tmpl = calcDisplayTemplate(epc_loyalty, label_cd, promo.nfor, promo.price, reference_price_amt)
    * def epc_reg_eq  = calcEqualizedPrice(epc_regular_price, epc_regular_nfor, unit_factor_amt, unit_size_cd, unit_per_cd)
    * def reg_eq      = calcEqualizedPrice(regular_price, regular_nfor, unit_factor_amt, unit_size_cd, unit_per_cd)
    * def promo_eq    = calcEqualizedPrice(promo.price, promo.rawNFor, unit_factor_amt, unit_size_cd, unit_per_cd)
    * def promo_qty_limit = calcPromoQtyLimit(posh_promo_qty_limit, promo.price)

    # ── Primary identity ──────────────────────────────────────────────────────
    Then match store_prices_row.item_id == upc

    # ── Section 10 — Metadata ─────────────────────────────────────────────────
    And match store_prices_row.event_type_cd == type
    And match store_prices_row.source_cd == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    And match store_prices_row.operator_id == operator_id

    # ── Section 4 — EPC regular price (set from SPA event) ───────────────────
    And match store_prices_row.epc_regular_price_amt == epc_regular_price
    And match store_prices_row.epc_regular_nfor_cnt == epc_regular_nfor
    And match store_prices_row.epc_regular_effective_ts == spa_effective_date
    And match store_prices_row.epc_regular_expiration_ts == regular_expiration_ts
    And match store_prices_row.epc_regular_equalized_price_amt == epc_reg_eq.amount
    And match store_prices_row.epc_regular_equalized_price_denomination == epc_reg_eq.denomination
    And match store_prices_row.epc_regular_equalized_price_unit == epc_reg_eq.unit

    # ── Section 8 — Display / template ───────────────────────────────────────
    And match store_prices_row.epc_display_template_txt == epc_disp_tmpl
    And match store_prices_row.epc_type_txt == "INSERT_LINKED_OFFER"
    And match store_prices_row.display_template_txt == display_template_txt

    # ── Section 7 — EPC linked offer / loyalty ────────────────────────────────
    And match store_prices_row.epc_linked_offer_cd == epc_linked_offer_cd
    And match store_prices_row.epc_loyalty_flg == epc_loyalty
    # linked_offer_cd: PRESERVED from POSH record — MODIFY never writes this column.
    And match store_prices_row.linked_offer_cd == expected_linked_offer_cd
    And match store_prices_row.coupon_type_cd == linked_offer_details_lkp_row.coupon_type_cd
    And match store_prices_row.buy_qty == linked_offer_details_lkp_row.buy_qty == null ? "null" : linked_offer_details_lkp_row.buy_qty
    And match store_prices_row.get_qty == linked_offer_details_lkp_row.get_qty == null ? "null" : linked_offer_details_lkp_row.get_qty
    And match store_prices_row.pct_off_vlu == linked_offer_details_lkp_row.pct_off_vlu
    And match store_prices_row.cents_off_amt == linked_offer_details_lkp_row.cents_off_amt == null ? "null" : linked_offer_details_lkp_row.cents_off_amt
    And match store_prices_row.reduced_price_amt == linked_offer_details_lkp_row.reduced_price_amt
    And match store_prices_row.reduced_qty_cnt == linked_offer_details_lkp_row.reduced_qty_cnt
    And match store_prices_row.loyalty_flg == "null"

    # ── Section 5 — EPC promo price ───────────────────────────────────────────
    And match store_prices_row.epc_promo_price_amt == promo.price
    And match store_prices_row.epc_promo_nfor_cnt == promo.nfor
    And match store_prices_row.epc_promo_effective_ts == spa_effective_date
    And match store_prices_row.epc_promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.epc_promo_equalized_price_amt == promo_eq.amount
    And match store_prices_row.epc_promo_equalized_price_denomination == promo_eq.denomination
    And match store_prices_row.epc_promo_equalized_price_unit == promo_eq.unit
    # getPromoQuantityLimit(currentPrice.promo_quantity_limit_vlu, promoPriceAmount)
    And match store_prices_row.epc_promo_quantity_limit_vlu == promo_qty_limit

    # ── Section 2 — Non-EPC regular price (PRESERVED from POSH record) ────────
    And match store_prices_row.regular_price_amt == regular_price
    And match store_prices_row.regular_nfor_cnt == regular_nfor
    And match store_prices_row.regular_effective_ts == regular_effective_ts
    And match store_prices_row.regular_expiration_ts == regular_expiration_ts
    And match store_prices_row.regular_equalized_price_amt == reg_eq.amount
    And match store_prices_row.regular_equalized_price_denomination == reg_eq.denomination
    And match store_prices_row.regular_equalized_price_unit == reg_eq.unit
    And match store_prices_row.regular_equivalized_unit_price == "null"

    # ── Section 3 — Non-EPC promo (timestamps set; price/nfor not written by SPA) ──
    And match store_prices_row.promo_price_amt == "null"
    And match store_prices_row.promo_nfor_cnt == "null"
    And match store_prices_row.promo_effective_ts == spa_effective_date
    And match store_prices_row.promo_expiration_ts == linked_offer_details_lkp_row.expiration_ts
    And match store_prices_row.promo_equalized_price_amt == "null"
    And match store_prices_row.promo_equalized_price_denomination == "null"
    And match store_prices_row.promo_equalized_price_unit == "null"
    And match store_prices_row.promo_equivalized_unit_price == "null"
    And match store_prices_row.promo_quantity_limit_vlu == "null"

    # ── Real-time price adjustment ────────────────────────────────────────────
    And match store_prices_row.real_time_price_adjustment_effective_ts == spa_effective_date
    And match store_prices_row.real_time_price_adjustment_expiration_ts == "9999-12-31T00:00:00Z"

    # ── Two-tier / label / reference (cleared or preserved from POSH) ─────────
    And match store_prices_row.two_tier_eligible_flag == two_tier_eligible_flag
    And match store_prices_row.label_cd == label_cd
    And match store_prices_row.reference_price_amt == reference_price_amt
    And match store_prices_row.reference_nfor_cnt == reference_nfor_cnt

    # ── Recall / UPC type (preserved from POSH record) ────────────────────────
    And match store_prices_row.recall_flg == recall_flg
    And match store_prices_row.upc_type == upc_type

    # ── Section 9 — Item attribute fields ────────────────────────────────────
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.sell_by_dsc == "null"
    And match store_prices_row.unit_of_measure == unit_of_measure

    # ── Section 6 — POS unit-pricing inputs (preserved from POSH record) ──────
    And match store_prices_row.unit_factor_amt == unit_factor_amt
    And match store_prices_row.unit_size_cd == unit_size_cd
    And match store_prices_row.unit_per_cd == unit_per_cd

    # ── Section 13 — POSH-preserved fields ────────────────────────────────────
    And match store_prices_row.electronic_article_surveillance_cd == electronic_article_surveillance_cd
    And match store_prices_row.women_infant_child_flg == women_infant_child_flg
    And match store_prices_row.fee_links_cd == fee_links_cd
    And match store_prices_row.price_required_flg == price_required_flg
    And match store_prices_row.quantity_required_flg == quantity_required_flg
    And match store_prices_row.tare_weight_cd == tare_weight_cd
    And match store_prices_row.restricted_sale_item_cd == restricted_sale_item_cd
    And match store_prices_row.fsa_flg == fsa_flg
    And match store_prices_row.weight_regular_price_required_flg == "null"
    And match store_prices_row.weight_promo_price_required_flg == "null"
    And match store_prices_row.e_vic_flag == "null"

    # ── Fields not in codebase ────────────────────────────────────────────────
    And match store_prices_row.default_promo_desc == "null"
    And match store_prices_row.promo_default_description == "null"
    And match store_prices_row.promo_secondary_description == "null"
    And match store_prices_row.regular_default_description == "null"
    And match store_prices_row.regular_secondary_description == "null"
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.health_saving_account_flg == "null"
    And match store_prices_row.calculated_promo_unit_price_amt == "null"
    And match store_prices_row.calculated_regular_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"


  # ───────────────────────────────────────────────────────────────────────────
  # @validate_restore
  # SPA_EPC_NETVALUE_RESTORE event.
  # Can only be applied when the existing record's eventTypeCd is a SPA event type;
  # throws SPA_RESTORE_CANNOT_BE_APPLIED otherwise.
  #
  # setEpcFieldsToCurrentPrice(new EpcFields(), currentPrice) nulls ALL 18 EPC fields.
  # epc_type_txt is NOT in setEpcFieldsToCurrentPrice → PRESERVED from prior SPA.
  # All non-EPC fields are PRESERVED from the prior SPA state.
  # setItemAttributesAtPriceToNull still clears average_weight, order_by, sell_by.
  #
  # This scenario validates only the RESTORE invariants (all EPC fields null, metadata).
  # Non-EPC fields (regular_*, promo timestamps, linked_offer_cd, etc.) are preserved
  # from the prior SPA state — assert these inline in your test scenario.
  #
  # Required params:
  #   store_prices_row  — Cassandra row fetched after RESTORE
  #   upc               — expected item_id
  #   parser            — Java.type('com.krogerqa.oneppc.utils.DateUtility')
  #   epc_type_txt      — preserved from prior SPA: "null" (no-offer) or
  #                       "INSERT_LINKED_OFFER" (prior SPA had a linked offer)
  #   operator_id       — preserved from prior SPA state; RESTORE does NOT re-set this field
  #                       (it is a non-EPC field not touched by setEpcFieldsToCurrentPrice)
  # ───────────────────────────────────────────────────────────────────────────
  @validate_restore
  Scenario: validate store_prices fields for SPA_EPC_NETVALUE_RESTORE event

    # ── Primary identity ──────────────────────────────────────────────────────
    Then match store_prices_row.item_id == upc

    # ── Section 10 — Metadata ─────────────────────────────────────────────────
    And match store_prices_row.event_type_cd == "SPA_EPC_NETVALUE_RESTORE"
    And match store_prices_row.source_cd == "ngpp-ppcrealtimeprice"
    * def actual_modified_ts = parser.parseDate(store_prices_row.modified_ts, "yyyy-MM-dd")
    And match actual_modified_ts == parser.getDate("yyyy-MM-dd", "UTC")
    # operator_id is NOT cleared by RESTORE — preserved from the prior SPA row
    And match store_prices_row.operator_id == operator_id

    # ── Section 4 — EPC regular price (all null — cleared by new EpcFields()) ──
    And match store_prices_row.epc_regular_price_amt == "null"
    And match store_prices_row.epc_regular_nfor_cnt == "null"
    And match store_prices_row.epc_regular_effective_ts == "null"
    And match store_prices_row.epc_regular_expiration_ts == "null"
    And match store_prices_row.epc_regular_equalized_price_amt == "null"
    And match store_prices_row.epc_regular_equalized_price_denomination == "null"
    And match store_prices_row.epc_regular_equalized_price_unit == "null"

    # ── Section 8 — Display / template ───────────────────────────────────────
    # epc_display_template_txt: cleared by new EpcFields() → null.
    And match store_prices_row.epc_display_template_txt == "null"
    # epc_type_txt: NOT cleared — preserved from prior SPA state. Pass as param.
    And match store_prices_row.epc_type_txt == epc_type_txt

    # ── Section 7 — EPC linked offer / loyalty (all null — cleared) ──────────
    And match store_prices_row.epc_linked_offer_cd == "null"
    And match store_prices_row.epc_loyalty_flg == "null"

    # ── Section 5 — EPC promo price (all null — cleared by new EpcFields()) ───
    And match store_prices_row.epc_promo_price_amt == "null"
    And match store_prices_row.epc_promo_nfor_cnt == "null"
    And match store_prices_row.epc_promo_effective_ts == "null"
    And match store_prices_row.epc_promo_expiration_ts == "null"
    And match store_prices_row.epc_promo_equalized_price_amt == "null"
    And match store_prices_row.epc_promo_equalized_price_denomination == "null"
    And match store_prices_row.epc_promo_equalized_price_unit == "null"
    And match store_prices_row.epc_promo_quantity_limit_vlu == "null"

    # ── Section 9 — Item attribute fields ────────────────────────────────────
    # setItemAttributesAtPriceToNull always clears these.
    And match store_prices_row.average_weight_per_unit_vlu == "null"
    And match store_prices_row.order_by_dsc == "null"
    And match store_prices_row.sell_by_dsc == "null"

    # ── Fields not in codebase ────────────────────────────────────────────────
    And match store_prices_row.epc_default_promo_desc == "null"
    And match store_prices_row.epc_promo_default_description == "null"
    And match store_prices_row.epc_promo_secondary_description == "null"
    And match store_prices_row.epc_regular_default_description == "null"
    And match store_prices_row.epc_regular_secondary_description == "null"
    And match store_prices_row.epc_calculated_promo_unit_price_amt == "null"
    And match store_prices_row.epc_calculated_regular_unit_price_amt == "null"
