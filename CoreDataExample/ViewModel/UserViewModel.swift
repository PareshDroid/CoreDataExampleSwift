//
//  UserViewModel.swift
//  RandomUser
//
//  Created by Paresh on 17/08/25.
//

import Foundation
import CoreData


class UserViewModel: ObservableObject {
    @Published var users: [User] = []
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false
    
    private(set) var hasLoaded = false

    func fetchUsers() {
        //guard is a control flow statement used to early exit a scope if certain conditions aren't met
        
        guard !hasLoaded else { return }
        
        //If hasLoaded is **true**, it means data has already been loaded → so we exit early and skip the network call.

        //If hasLoaded is **false**, it means data hasn’t been loaded yet → continue and call fetchUsersFromNetwork().
        
        let storedUsers = CoreDataManager.shared.fetchUsers()
            if !storedUsers.isEmpty {
                // Load from Core Data
                self.users = storedUsers.map { userEntity in
                    User(
                        gender: "unknown",
                        name: User.Name(title: "", first: userEntity.name ?? "", last: ""),
                        location: User.Location(
                            street: .init(number: 0, name: ""),
                            city: userEntity.city ?? "",
                            state: "",
                            country: userEntity.country ?? "",
                            coordinates: .init(latitude: "", longitude: ""),
                            timezone: .init(offset: "", description: "")
                        ),
                        email: userEntity.email ?? "",
                        login: User.Login(uuid: userEntity.uuid ?? "", username: "", password: ""),
                        dob: User.DateInfo(date: "", age: Int(userEntity.age)),
                        registered: User.DateInfo(date: "", age: 0),
                        phone: userEntity.phone ?? "",
                        cell: "",
                        idField: .init(name: "", value: nil),
                        picture: .init(large: "", medium: "", thumbnail: userEntity.thumbnailUrl ?? ""),
                        nat: ""
                    )
                }
                hasLoaded = true
            } else {
                fetchUsersFromNetwork()
            }
    }

    func forceReload() {
        fetchUsersFromNetwork()
    }

    private func fetchUsersFromNetwork() {
        hasLoaded = true
        isLoading = true
        errorMessage = nil

        guard let url = URL(string: "https://randomuser.me/api/?results=10") else {
            errorMessage = "Invalid URL"
            isLoading = false
            return
        }

        URLSession.shared.dataTask(with: url) { [weak self] data, response, error in
            DispatchQueue.main.async { // Ensures UI is updated on main thread
                self?.isLoading = false //loading has finished so marking the loading as false

                if let error = error {
                    self?.errorMessage = error.localizedDescription //if network error then set the error message and exit early
                    return
                }

                guard let data = data else {
                    self?.errorMessage = "No data" // if no data came back (though no error occurred), set a different error message and exit early.
                    return
                }

                do {
                    let decoded = try JSONDecoder().decode(RandomUserResponse.self, from: data) //parse data using the defined data model
                    self?.users = decoded.results
                    CoreDataManager.shared.saveUsers(decoded.results)
                } catch {
                    self?.errorMessage = "Decoding error: \(error.localizedDescription)" //if decoding fails set the respective error message
                }
            }
        }.resume()
    }
}
