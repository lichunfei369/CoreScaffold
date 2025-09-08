//
//  CoreDataManager.swift
//  CoreScaffold
//
//  Created by 李春菲 on 2025/9/8.
//

import Foundation
import CoreData

/// Core Data 管理工具类 - 用于复杂的关系型数据存储
final class CoreDataManager {
    
    static let shared = CoreDataManager()
    
    // MARK: - Core Data Stack
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: "CoreScaffold")
        container.loadPersistentStores { (storeDescription, error) in
            if let error = error as NSError? {
                fatalError("Unresolved error \(error), \(error.userInfo)")
            }
        }
        return container
    }()
    
    var viewContext: NSManagedObjectContext {
        return persistentContainer.viewContext
    }
    
    // MARK: - 上下文管理
    
    func newBackgroundContext() -> NSManagedObjectContext {
        return persistentContainer.newBackgroundContext()
    }
    
    func saveContext() {
        let context = viewContext
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
    
    func saveBackgroundContext(_ context: NSManagedObjectContext) {
        if context.hasChanges {
            do {
                try context.save()
            } catch {
                let nserror = error as NSError
                fatalError("Unresolved error \(nserror), \(nserror.userInfo)")
            }
        }
    }
    
    // MARK: - 通用 CRUD 操作
    
    /// 创建新对象
    func create<T: NSManagedObject>(_ type: T.Type) -> T {
        let context = viewContext
        let entityName = String(describing: type)
        let object = NSEntityDescription.insertNewObject(forEntityName: entityName, into: context) as! T
        return object
    }
    
    /// 批量创建对象（后台线程）
    func batchCreate<T: NSManagedObject>(_ type: T.Type, count: Int, configuration: @escaping (T, Int) -> Void) {
        let backgroundContext = newBackgroundContext()
        backgroundContext.perform {
            for i in 0..<count {
                let entityName = String(describing: type)
                let object = NSEntityDescription.insertNewObject(forEntityName: entityName, into: backgroundContext) as! T
                configuration(object, i)
            }
            self.saveBackgroundContext(backgroundContext)
        }
    }
    
    /// 读取所有对象
    func fetchAll<T: NSManagedObject>(_ type: T.Type, predicate: NSPredicate? = nil, sortDescriptors: [NSSortDescriptor]? = nil) -> [T] {
        let context = viewContext
        let entityName = String(describing: type)
        let fetchRequest = NSFetchRequest<T>(entityName: entityName)
        fetchRequest.predicate = predicate
        fetchRequest.sortDescriptors = sortDescriptors
        
        do {
            return try context.fetch(fetchRequest)
        } catch {
            print("Fetch failed: \(error)")
            return []
        }
    }
    
    /// 读取单个对象
    func fetchFirst<T: NSManagedObject>(_ type: T.Type, predicate: NSPredicate? = nil) -> T? {
        let results = fetchAll(type, predicate: predicate)
        return results.first
    }
    
    /// 根据 ID 读取对象
    func fetchById<T: NSManagedObject>(_ type: T.Type, id: String) -> T? {
        let predicate = NSPredicate(format: "id == %@", id)
        return fetchFirst(type, predicate: predicate)
    }
    
    /// 更新对象
    func update<T: NSManagedObject>(_ object: T, updates: @escaping (T) -> Void) {
        let context = viewContext
        context.perform {
            updates(object)
            self.saveContext()
        }
    }
    
    /// 删除对象
    func delete<T: NSManagedObject>(_ object: T) {
        let context = viewContext
        context.delete(object)
        saveContext()
    }
    
    /// 批量删除对象
    func batchDelete<T: NSManagedObject>(_ type: T.Type, predicate: NSPredicate? = nil) {
        let context = viewContext
        let entityName = String(describing: type)
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
        fetchRequest.predicate = predicate
        
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            try context.execute(deleteRequest)
            saveContext()
        } catch {
            print("Batch delete failed: \(error)")
        }
    }
    
    /// 统计数量
    func count<T: NSManagedObject>(_ type: T.Type, predicate: NSPredicate? = nil) -> Int {
        let context = viewContext
        let entityName = String(describing: type)
        let fetchRequest = NSFetchRequest<T>(entityName: entityName)
        fetchRequest.predicate = predicate
        
        do {
            return try context.count(for: fetchRequest)
        } catch {
            print("Count failed: \(error)")
            return 0
        }
    }
    
    // MARK: - 高级查询
    
    /// 分页查询
    func fetchPaginated<T: NSManagedObject>(_ type: T.Type, 
                                            predicate: NSPredicate? = nil, 
                                            sortDescriptors: [NSSortDescriptor]? = nil, 
                                            page: Int, 
                                            pageSize: Int) -> [T] {
        let context = viewContext
        let entityName = String(describing: type)
        let fetchRequest = NSFetchRequest<T>(entityName: entityName)
        fetchRequest.predicate = predicate
        fetchRequest.sortDescriptors = sortDescriptors
        fetchRequest.fetchOffset = page * pageSize
        fetchRequest.fetchLimit = pageSize
        
        do {
            return try context.fetch(fetchRequest)
        } catch {
            print("Paginated fetch failed: \(error)")
            return []
        }
    }
    
    /// 异步查询
    func fetchAsync<T: NSManagedObject>(_ type: T.Type, 
                                        predicate: NSPredicate? = nil, 
                                        sortDescriptors: [NSSortDescriptor]? = nil, 
                                        completion: @escaping ([T]) -> Void) {
        let backgroundContext = newBackgroundContext()
        backgroundContext.perform {
            let entityName = String(describing: type)
            let fetchRequest = NSFetchRequest<T>(entityName: entityName)
            fetchRequest.predicate = predicate
            fetchRequest.sortDescriptors = sortDescriptors
            
            do {
                let results = try backgroundContext.fetch(fetchRequest)
                DispatchQueue.main.async {
                    completion(results)
                }
            } catch {
                print("Async fetch failed: \(error)")
                DispatchQueue.main.async {
                    completion([])
                }
            }
        }
    }
    
    // MARK: - 数据迁移和备份
    
    /// 导出数据到 JSON
    func exportToJSON<T: NSManagedObject & Encodable>(_ type: T.Type) -> String? {
        let objects = fetchAll(type)
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        
        do {
            let data = try encoder.encode(objects)
            return String(data: data, encoding: .utf8)
        } catch {
            print("Export failed: \(error)")
            return nil
        }
    }
    
    /// 从 JSON 导入数据
    func importFromJSON<T: NSManagedObject & Decodable>(_ type: T.Type, jsonString: String) {
        guard let data = jsonString.data(using: .utf8) else { return }
        
        let decoder = JSONDecoder()
        do {
            let objects = try decoder.decode([T].self, from: data)
            // 这里需要根据具体实现来处理对象的保存
            print("Imported \(objects.count) objects")
        } catch {
            print("Import failed: \(error)")
        }
    }
    
    // MARK: - 数据库维护
    
    /// 清空所有数据
    func clearAllData() {
        let entityNames = persistentContainer.managedObjectModel.entities.compactMap { $0.name }
        
        for entityName in entityNames {
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: entityName)
            let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
            
            do {
                try viewContext.execute(deleteRequest)
            } catch {
                print("Clear data failed for entity \(entityName): \(error)")
            }
        }
        
        saveContext()
    }
    
    /// 检查数据库大小
    func databaseSize() -> String {
        let storeURL = persistentContainer.persistentStoreCoordinator.persistentStores.first?.url
        guard let url = storeURL else { return "Unknown" }
        
        do {
            let attributes = try FileManager.default.attributesOfItem(atPath: url.path)
            if let size = attributes[.size] as? Int64 {
                let formatter = ByteCountFormatter()
                formatter.allowedUnits = [.useMB, .useKB]
                formatter.countStyle = .file
                return formatter.string(fromByteCount: size)
            }
        } catch {
            print("Get database size failed: \(error)")
        }
        
        return "Unknown"
    }
}