//
//  SupabaseClient.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//  Updated 4/8/26 — added date decoding strategy
//

import Foundation
import Supabase

struct AppConstants {
    static let projectURLString = "https://aydsuhaohmwiexjkkozm.supabase.co"
    static let projectAPIKey = "sb_publishable_pdVI_vkbTWGVG6GRGsCa9w_l3w2mDxQ"
}

let supabase = SupabaseClient(
    supabaseURL: URL(string: AppConstants.projectURLString)!,
    supabaseKey: AppConstants.projectAPIKey
)
