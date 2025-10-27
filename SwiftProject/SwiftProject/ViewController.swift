//
//  ViewController.swift
//  SwiftProject
//
//  Created by Vemulavada Swamy on 14/10/25.
//

import UIKit
import RealmSwift
import Combine
import CreekSDK
class ViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }


}

/*
 Design an APP Sync latest values which support like Spo2 HR,Stress,etc...
 
 */

//MARK: Create Generic Realm Saving

protocol UnitWorkProtocol {
    func fetch(perform: () throws -> Void ) throws
}

class UnitWork : UnitWorkProtocol {
    func fetch(perform: () throws -> Void) throws {
            try perform()
    }
}

protocol RealmOperationProtocol<T> {
    associatedtype T
    func save(item:[T]) throws
    func fetchRealmData()->[T]
}


// Third-party SDK class
class TitanHeartSDK {
    func begin() {}
    func end() {}
    var onHeartRate: ((Int) -> Void)?
}


protocol HealthMetricServiceProtocol {
    associatedtype value
    func startObserve()
    func stopObserve()
    var value:AnyPublisher<value,Never>{get}
}

class HeartRateService : HealthMetricServiceProtocol {
    typealias value = Int
    private let sdk = TitanHeartSDK()
    private var passThroughSubject = PassthroughSubject<Int,Never>()
    func startObserve() {
        sdk.begin()
    }
    init() {
        sdk.onHeartRate = { value in
            self.passThroughSubject.send(value)
        }
    }
    func stopObserve() {
        sdk.end()
    }
    
    var value: AnyPublisher<Int, Never> {
        passThroughSubject.eraseToAnyPublisher()
    }
    
    
}

class GenericRealmOpeation<T:Object>:RealmOperationProtocol {
    private let realm = try! Realm()
    private let unitWork:UnitWorkProtocol
    init(unitWork: UnitWorkProtocol) {
        self.unitWork = unitWork
    }
    func save(item: [T]) throws {
        try unitWork.fetch {
             realm.add(item)
        }
    }
    
    func fetchRealmData() -> [T] {
        Array(realm.objects(T.self))
    }
}
protocol GenericMetricUsecasep {
    associatedtype metric
    func save(values:[Date:metric]) async throws
}
class GenericMetricUsecase<T:Object>:GenericMetricUsecasep {
    private let map: (Date, Int) -> T
    typealias metric = Int
    private let realmReposir : any RealmOperationProtocol<T>
    init(realmReposir: any RealmOperationProtocol<T>, map: @escaping (Date, Int) -> Object) {
        self.realmReposir = realmReposir
        self.map = map as! (Date, Int) -> T
    }
    func save(values: [Date : Int]) async throws {
        let entities = values.map { map($0.key, $0.value) }
        try  realmReposir.save(item: entities)
    }
}
class HREntit:Object {
    
}
