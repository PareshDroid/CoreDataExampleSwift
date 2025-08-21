//
//  CoreDataManager.swift
//  CoreDataExample
//
//  Created by Paresh on 21/08/25.
//

import CoreData

class CoreDataManager {
    static let shared = CoreDataManager()

    let context = PersistenceController.shared.container.viewContext

    func saveUsers(_ users: [User]) {
        deleteAllUsers() // Optional: to avoid duplicates

        for user in users {
            let entity = UserEntity(context: context)
            entity.uuid = user.login.uuid
            entity.name = user.name.full
            entity.email = user.email
            entity.thumbnailUrl = user.picture.thumbnail
            entity.phone = user.phone
            entity.city = user.location.city
            entity.country = user.location.country
            entity.age = Int16(user.dob.age)
        }

        do {
            try context.save()
        } catch {
            print("Failed to save users: \(error)")
        }
    }

    func fetchUsers() -> [UserEntity] {
        let request: NSFetchRequest<UserEntity> = UserEntity.fetchRequest()
        do {
            return try context.fetch(request)
        } catch {
            print("Fetch failed: \(error)")
            return []
        }
    }

    func deleteAllUsers() {
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = UserEntity.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)

        do {
            try context.execute(deleteRequest)
            try context.save()
        } catch {
            print("Delete failed: \(error)")
        }
    }
}
