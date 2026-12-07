<?php

/*
 * Resellers: approved players buy Store packages as gift cards and sell them their own way.
 * Every value can be changed in the admin panel (Site Settings → Resellers).
 */
return [

    'enabled' => (bool) env('RESELLERS_ENABLED', false),

    // Gift cards are bought with a cart (any number). The discount grows with cards sold
    // (redeemed by players): sales => percent; never more than max_discount.
    'sales_tiers' => [0 => 10, 25 => 15, 75 => 20, 200 => 25, 500 => 30],
    'max_discount' => 30,
    // With a staff discount code (Resellers > Discount codes) on top, the total stops here.
    'max_total_discount' => 40,

    // Lowest local price a reseller may ask, as a share of the Store price (sale days: event_map_percent).
    'map_percent' => 90,
    'event_map_percent' => 85,

    // Unsold cards a new reseller may hold at once; grows with sales (see App\Resellers\Stock::limit).
    'first_stock_limit' => 50,

    // Automatic pre-check of applications (0-100): below reject, from approve, between staff decide.
    'auto_reject_below' => 30,
    'auto_approve_from' => 70,
    'reapply_days' => 30,

    // (old request system, kept for its history) buyer cancels before a break; off-site chat strikes
    'cancel_limit' => 3,
    'offsite_strikes' => 3,

];
