//
//  APIManager.swift
//  TestMVVM-Repository
//
//  Created by IBArts on 09/12/25.
//

import Foundation
import UIKit

enum ResponseError: Error {
    case httpError(APIError)
    case decodingError(String)
    case noData
    case networkError(String)
    case unauthenticated(String, Int)
    case unauthorized(String, Int)
    case badRequest(String, Int)
    case notFound(String,Int)
    case badURL
    case internalServerError(String, Int)
    case unknown(String)
    
    init(error: Error) {
        if let apiError = error as? APIError {
            self = .httpError(apiError)
        } else if let urlError = error as? URLError {
            self = .networkError(urlError.localizedDescription)
        } else {
            self = .unknown(error.localizedDescription)
        }
    }
    
    var localizedDescription: String {
        switch self {
        case .httpError(let apiError):
            return apiError.errorDescription ?? "HTTP Error"
        case .decodingError(let message):
            return "Decoding Error: \(message)"
        case .noData:
            return "No data received from server"
        case .networkError(let message):
            return "Network Error: \(message)"
        case .unauthenticated(let message, let statusCode):
            return "\(message)"
        case .unauthorized(let message, let statusCode):
            return "\(message)"
        case .badRequest(let message, let statusCode):
            return "\(message)"
        case .notFound(let message, let statusCode):
            return "\(message) "
        case .badURL:
            return "Invalid URL"
        case .internalServerError(let message, let statusCode):
            return "\(message) "
        case .unknown(let message):
            return "Unknown error: \(message)"
        }
    }
    
    var statusCode: Int? {
        switch self {
        case .httpError(let apiError):
            return apiError.statusCode
        case .unauthenticated(_, let statusCode),
             .unauthorized(_, let statusCode),
             .badRequest(_, let statusCode),
             .internalServerError(_, let statusCode):
            return statusCode
        default:
            return nil
        }
    }
}

struct APIError: LocalizedError {
    var message: String
    var statusCode: Int?
    
    var errorDescription: String? {
        if let code = statusCode {
            return "\(message) (Code: \(code))"
        } else {
            return message
        }
    }
}


//  MARK: HTTPS Methods.
enum HTTPMethod: String {
    case GET, POST, PUT, DELETE
}





// MARK: - Main API Service
final class APIManager {
    
    static let shared = APIManager()
    private let session: URLSession
    private let decoder: JSONDecoder
    
    private init() {
        self.session = URLSession.shared
        self.decoder = JSONDecoder()
        // Configure decoder if needed
        // decoder.keyDecodingStrategy = .convertFromSnakeCase
        // decoder.dateDecodingStrategy = .iso8601
    }
    
    // MARK: - Main Request Method
    func request<T: Decodable>(
        urlString: String,
        method: HTTPMethod = .GET,
        parameters: [String: Any]? = nil,
        token: String? = nil,
        cookies: [String: String]? = nil
    ) async throws -> T
    {
        print("📡 [APIManager] REQUEST: \(method.rawValue) \(urlString)")
        if let params = parameters {
            print("📡 [APIManager] Parameters: \(params)")
        }
       
        // Validate URL
        guard let url = URL(string: urlString) else {
            print("❌ [APIManager] Invalid URL: \(urlString)")
            throw ResponseError.badURL
        }
        
        // Create request
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    
        request.setValue("Accept-Language", forHTTPHeaderField: "\(Utils.SELECTED_LANGUAGE)")
        
        // Add cookies if provided
        if let cookies = cookies {
            let cookieHeader = cookies.map { "\($0.key)=\($0.value)" }.joined(separator: "; ")
            request.setValue(cookieHeader, forHTTPHeaderField: "Cookie")
        }
        
        // Add authorization token if provided
        if let token = token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        // Encode parameters for POST or PUT
        if (method == .POST || method == .PUT), let params = parameters {
            do {
                request.httpBody = try JSONSerialization.data(withJSONObject: params, options: [])
            } catch {
                print("❌ [APIManager] Failed to encode parameters: \(error)")
                throw ResponseError.decodingError("Failed to encode parameters: \(error.localizedDescription)")
            }
        }
        
        // Perform the request
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ [APIManager] Invalid response type")
                throw ResponseError.unknown("Invalid response from server")
            }
            
            print("📥 [APIManager] RESPONSE STATUS: \(httpResponse.statusCode)")
            print("📥 [APIManager] RESPONSE BODY: \(String(data: data, encoding: .utf8) ?? "")")
          
            
            // Handle HTTP status codes
            try handleHTTPStatusCode(httpResponse, data: data)
            
            // Validate data exists
            guard !data.isEmpty else {
                print("❌ [APIManager] No data received from server")
                throw ResponseError.noData
            }
            
           
            
            // Decode response
            do {
                let decodedObject = try decoder.decode(T.self, from: data)
                print("✅ [APIManager] Successfully decoded response of type \(T.self)")
                return decodedObject
            } catch {
                print("❌ [APIManager] Decoding failed: \(error)")
                // Try to extract server error message if decoding fails
                if let errorResponse = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let errorMessage = errorResponse["message"] as? String ?? errorResponse["error"] as? String {
                    throw ResponseError.httpError(APIError(message: errorMessage, statusCode: httpResponse.statusCode))
                } else {
                    throw ResponseError.decodingError("Failed to decode response: \(error.localizedDescription)")
                }
            }
            
        } catch {
            print("❌ [APIManager] ERROR: \(error.localizedDescription)")
            // Convert URLSession errors to our ResponseError type
            if let responseError = error as? ResponseError {
                throw responseError
            } else {
                throw ResponseError(error: error)
            }
        }
    }
    
    // MARK: - HTTP Status Code Handler
    private func handleHTTPStatusCode(_ response: HTTPURLResponse, data: Data) throws {
        let statusCode = response.statusCode
        
        switch statusCode {
        case 200...299:
            return // Success
            
        case 400:
            let message = extractErrorMessage(from: data) ?? "Bad Request"
            throw ResponseError.badRequest(message, statusCode)
            
        case 401:
          //  SessionManager.shared.resetAll() // Clear session on unauthorized
            let message = extractErrorMessage(from: data) ?? "Unauthenticated"
            throw ResponseError.unauthenticated(message, statusCode)
            
        case 403:
            let message = extractErrorMessage(from: data) ?? "Unauthorized"
            throw ResponseError.unauthorized(message, statusCode)
            
        case 404:
            let message = extractErrorMessage(from: data) ?? "Not found"
            throw ResponseError.notFound(message, statusCode)
                // throw ResponseError.notFound
            
        case 500:
            let message = extractErrorMessage(from: data) ?? "Internal Server Error"
            throw ResponseError.internalServerError(message, statusCode)
            
        default:
            let message = extractErrorMessage(from: data) ?? "Request failed"
            throw ResponseError.httpError(APIError(message: message, statusCode: statusCode))
        }
    }
    
    // MARK: - Error Message Extraction
    private func extractErrorMessage(from data: Data) -> String? {
        guard !data.isEmpty,
              let errorResponse = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] else {
            return nil
        }
        
        return errorResponse["error"] as? String ??
               errorResponse["message"] as? String ??
               errorResponse["detail"] as? String
    }
    
    
    
    
    // MARK: - Convenience Methods for Common HTTP Methods
    
    func get<T: Decodable>(
        _ urlString: String,
        token: String? = nil,
        cookies: [String: String]? = nil
    ) async throws -> T {
        return try await request(
            urlString: urlString,
            method: .GET,
            token: token,
            cookies: cookies
        )
    }
    
    func post<T: Decodable>(
        _ urlString: String,
        parameters: [String: Any]? = nil,
        token: String? = nil,
        cookies: [String: String]? = nil
    ) async throws -> T {
        return try await request(
            urlString: urlString,
            method: .POST,
            parameters: parameters,
            token: token,
            cookies: cookies
        )
    }
    
    func put<T: Decodable>(
        _ urlString: String,
        parameters: [String: Any]? = nil,
        token: String? = nil,
        cookies: [String: String]? = nil
    ) async throws -> T {
        return try await request(
            urlString: urlString,
            method: .PUT,
            parameters: parameters,
            token: token,
            cookies: cookies
        )
    }
    
    func delete(
        _ urlString: String,
        token: String? = nil,
        cookies: [String: String]? = nil
    ) async throws {
        let _: EmptyResponse = try await request(
            urlString: urlString,
            method: .DELETE,
            token: token,
            cookies: cookies
        )
    }
}

// MARK: - Empty Response for requests that don't return data
struct EmptyResponse: Decodable {}


// MARK:
extension APIManager {
    
    // MARK: - Multipart Upload Method (for file uploads)
    func uploadMultipart<T: Decodable>(
        urlString: String,
        method: HTTPMethod = .POST,
        parameters: [String: Any]? = nil,
        image: UIImage?,
        imageKey: String = "avatar",
        token: String? = nil,
        cookies: [String: String]? = nil
    ) async throws -> T {
        
        print("FullUrl: \(urlString)")
        
        // Validate URL
        guard let url = URL(string: urlString) else {
            throw ResponseError.badURL
        }
        
        // Create request
        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        
        // Create boundary for multipart/form-data
        let boundary = UUID().uuidString
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.setValue("Accept-Language", forHTTPHeaderField: "\(Utils.SELECTED_LANGUAGE)")
        
        // Add cookies if provided
        if let cookies = cookies {
            let cookieHeader = cookies.map { "\($0.key)=\($0.value)" }.joined(separator: "; ")
            request.setValue(cookieHeader, forHTTPHeaderField: "Cookie")
        }
        
        // Add authorization token if provided
        if let token = token {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        
        var body = Data()
        
        // Add text parameters
        if let parameters = parameters {
            for (key, value) in parameters {
                body.append("--\(boundary)\r\n")
                body.append("Content-Disposition: form-data; name=\"\(key)\"\r\n\r\n")
                body.append("\(value)\r\n")
            }
        }
        
        // Add image if provided
        if let image = image,
           let imageData = image.jpegData(compressionQuality: 0.8) {
            body.append("--\(boundary)\r\n")
            body.append("Content-Disposition: form-data; name=\"\(imageKey)\"; filename=\"profile.jpg\"\r\n")
            body.append("Content-Type: image/jpeg\r\n\r\n")
            body.append(imageData)
            body.append("\r\n")
        }
        
        // End boundary
        body.append("--\(boundary)--\r\n")
        
        request.httpBody = body
        
        // Perform the request
        do {
            let (data, response) = try await session.data(for: request)
            
            // Debug print
            print("JSON Response:", String(data: data, encoding: .utf8) ?? "")
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw ResponseError.unknown("Invalid response from server")
            }
            
            // Handle HTTP status codes (reuse your existing method)
            try handleHTTPStatusCode(httpResponse, data: data)
            
            // Validate data exists
            guard !data.isEmpty else {
                throw ResponseError.noData
            }
            
            // Decode response
            do {
                let decodedObject = try decoder.decode(T.self, from: data)
                return decodedObject
            } catch {
                // Try to extract server error message if decoding fails
                if let errorResponse = try? JSONSerialization.jsonObject(with: data, options: []) as? [String: Any],
                   let errorMessage = errorResponse["message"] as? String ?? errorResponse["error"] as? String {
                    throw ResponseError.httpError(APIError(message: errorMessage, statusCode: httpResponse.statusCode))
                } else {
                    throw ResponseError.decodingError("Failed to decode response: \(error.localizedDescription)")
                }
            }
            
        } catch {
            print("[APIManager] ERROR \(error.localizedDescription)")
            // Convert URLSession errors to our ResponseError type
            if let responseError = error as? ResponseError {
                throw responseError
            } else {
                throw ResponseError(error: error)
            }
        }
    }
}

