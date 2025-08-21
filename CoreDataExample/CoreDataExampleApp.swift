//
//  CoreDataExampleApp.swift
//  CoreDataExample
//
//  Created by Paresh on 21/08/25.
//

import SwiftUI

@main
struct CoreDataExampleApp: App {
    
    let persistenceController = PersistenceController.shared
    
    var body: some Scene {
        WindowGroup {
            UserListView().environment(\.managedObjectContext, persistenceController.container.viewContext)
        }
    }
}
