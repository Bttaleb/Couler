//
//  Tips.swift
//  Couler
//
//  Created by Nyla Wilson on 6/9/26.
//

import SwiftUI
import TipKit

/// STORYVIEW
struct StoryViewTip: Tip {
    
    var title: Text {
        Text("Your Design Fashion Process, All in One Place")
            .foregroundStyle(.black)
    } // title ending brace
    
    var message: Text? {
        Text("Use the progress bar to navigate to any phase of the fashion design process at any time")
            .foregroundStyle(.black)
    } // message ending brace
    
} // storyview tip ending brace

/// DESIGNVIEW
struct DesignViewTip: Tip {
    
    static let userAddedLook = Event(id: "userAddedLook")
    
    var title: Text {
        Text("Delete Looks")
            .foregroundStyle(.white)
    } // title ending brace
    
    var message: Text? {
        Text("Slide to delete a look that's no longer needed")
            .foregroundStyle(.white)
    } // message ending brace
    
    var rules: [Rule] {
        [
            #Rule(Self.userAddedLook) { event in event.donations.count >= 1 }
        ]
    } // rule ending brace
    
} // deleted look tip ending brace

// WILL BE IMPLEMENTED ONCE THE RENAME FEATURE IS FUNCTIONING
struct RenameLook_DesignTip: Tip {
    var title: Text {
        Text("Customize Your Collection")
    } // title ending brace

    var message: Text? {
        Text("Long press to rename your looks to fit your collection")
    } // message ending brace
} // rename look tip ending brace

/// FABRICVIEW
struct FabricViewTip: Tip {
    var title: Text {
        Text("Return To Collections")
            .foregroundStyle(.black)
    } // title ending brace

    var message: Text? {
        Text("Leave The Process At Anytime, All Progress Saved")
            .foregroundStyle(.black)
    } // text ending brace
} // logo button tip ending brace

