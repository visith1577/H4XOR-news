//
//  NetworkManager.swift
//  H4XOR news
//
//  Created by visith kumarapperuma on 2025-10-29.
//

import Foundation
internal import Combine

class NetworkManager: ObservableObject {
    
    @Published var posts = [Post]()
    private var cancellables = Set<AnyCancellable>()
    
    func fetchData() {
        guard let url = URL(string: "https://hacker-news.firebaseio.com/v0/topstories.json?print=pretty") else {
            return
        }
        
        URLSession.shared.dataTaskPublisher(for: url)
            .map(\.data)
            .decode(type: [Int].self, decoder: JSONDecoder())
            .map { Array($0.prefix(5)) }
            .flatMap { ids -> AnyPublisher<[Post], Error> in
                let storyPublishers = ids.map { self.fetchStory(for: $0) }
                return Publishers.MergeMany(storyPublishers)
                    .collect()
                    .eraseToAnyPublisher()
            }
            .receive(on: DispatchQueue.main)
            .sink { completion in
                switch completion {
                case .failure(let error):
                    print("❌ Error: \(error)")
                case .finished:
                    break
                }
            } receiveValue: { [weak self] fetchedPosts in
                self?.posts = fetchedPosts.sorted { ($0.score ?? 0) > ($1.score ?? 0) }
            }
            .store(in: &cancellables)
    }
    
    private func fetchStory(for id: Int) -> AnyPublisher<Post, Error> {
        let url = URL(string: "https://hacker-news.firebaseio.com/v0/item/\(id).json?print=pretty")!
        return URLSession.shared.dataTaskPublisher(for: url)
            .tryMap { data, _ in
                try JSONDecoder().decode(Post.self, from: data)
            }
            .eraseToAnyPublisher()
    }
}
