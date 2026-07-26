//
//  NetworkError.swift
//  Earthquakes
//
//  Created by fanglei on 2026/7/25.
//

import Foundation

enum NetworkError: LocalizedError {
    case invalidURL
    case noData
    case decodingError
    case networkError(Error)
    case serverError(statusCode: Int)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "无效的 URL"
        case .noData:
            return "服务器未返回数据"
        case .decodingError:
            return "数据解析失败"
        case .networkError(let error):
            return "网络请求失败：\(error.localizedDescription)"
        case .serverError(let statusCode):
            return "服务器错误，状态码：\(statusCode)"
        }
    }
}
