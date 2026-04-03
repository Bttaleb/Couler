//
//  SupabaseClient.swift
//  Atelier
//
//  Created by Bassel Taleb on 4/1/26.
//

import Foundation
import Supabase


let supabaseUrl = URL(string: "https://aydsuhaohmwiexjkkozm.supabase.co")!
let supabaseKey: String = "sb_publishable_pdVI_vkbTWGVG6GRGsCa9w_l3w2mDxQ"
let supabase = SupabaseClient(supabaseURL: supabaseUrl, supabaseKey: supabaseKey)
    

