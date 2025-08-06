//
//  GameRoomRouter.swift
//  KKDollar-iOS
//
//  Created by Jatin's iMac on 27/06/25.
//

import Foundation
import Alamofire

enum GameRoomRouter: URLRequestConvertible {
    
    case getRecordList(data: RequestGetRecord) //
    case getMoneyChangeList(pageSize: Int, currentPage: Int, startDate: String, endDate: String)
    case getRecordDetail(data: PageResultData)
    case getGameRule(gameId: Int, playType: Int) //
    case getFilterGameNameList
    case getFilterGameTableList(gameId: String)
    case getFilterCurrencyList
    
    var path: String {
        switch self {
        case .getRecordList:
            return "/findBetList"
        case .getMoneyChangeList:
            return "/accountChange/accountChangeList"
        case .getRecordDetail:
            return "/findBetDetail"
        case .getGameRule:
            return "/getRuleImage"
        case .getFilterGameNameList:
            return "/game/kk/gameInfo/list"
        case .getFilterGameTableList:
            return "/getGameTableList"
        case .getFilterCurrencyList:
            return "/game/kk/getCurrencyList"
        }
    }
    
    var method: HTTPMethod {
        switch self {
        case .getRecordList:
            return .get
        case .getMoneyChangeList:
            return .post
        case .getRecordDetail:
            return .get
        case .getGameRule:
            return .get
        case .getFilterGameNameList:
            return .get
        case .getFilterGameTableList:
            return .get
        case .getFilterCurrencyList:
            return .get
        }
    }
    
    var encoding: URLEncoding {
        switch self {
        default:
            return .default
        }
    }
    
    func asURLRequest() throws -> URLRequest {
        var request = URLRequest(url: URL(string: Constants.baseUrl + Constants.TGUrl + path)!)
        request.httpMethod = method.rawValue

        var parameters = Parameters()
        switch self {
        case .getRecordList(data: let objParam):
            var urlComponents = URLComponents(string: request.url!.absoluteString)!
            var queryItems: [URLQueryItem] = [
                URLQueryItem(name: "pageSize", value: "\(objParam.pageSize)"),
                URLQueryItem(name: "pageNum", value: "\(objParam.currentPage)"),
                URLQueryItem(name: "startDate", value: objParam.startDate.replacingOccurrences(of: " ", with: "+")),
                URLQueryItem(name: "endDate", value: objParam.endDate.replacingOccurrences(of: " ", with: "+"))
            ]
            
            if objParam.gameId.count > 0 {
                queryItems.append(URLQueryItem(name: "gameId", value: "\(objParam.gameId)"))
            }
            
            if objParam.tableNo.count > 0 {
                queryItems.append(URLQueryItem(name: "tableNo", value: objParam.tableNo))
            }
            
            if objParam.secondCurrency.count > 0 {
                queryItems.append(URLQueryItem(name: "secondCurrency", value: objParam.secondCurrency))
            }
            
            if objParam.status.count > 0 {
                queryItems.append(URLQueryItem(name: "status", value: objParam.status))
            }
            
            urlComponents.queryItems = queryItems
            request = URLRequest(url: urlComponents.url!)
            request = try encoding.encode(request, with: parameters)

        case .getMoneyChangeList(pageSize: let pageSize, currentPage: let currPage, startDate: let startDate, endDate: let endDate):
            parameters["pageSize"] = pageSize
            parameters["pageNum"] = currPage
            parameters["startTime"] = startDate
            parameters["endTime"] = endDate
            print("parameters :\(parameters)")
            let data = try JSONSerialization.data(withJSONObject: parameters, options: [])
            request.httpBody = data
            
        case .getRecordDetail(data: let data):
            parameters["bootNo"] = data.bootNo ?? ""
            parameters["gameId"] = data.gameID ?? ""
            parameters["roundNo"] = data.roundNo ?? ""
            parameters["tableNo"] = data.tableNo ?? ""
            request.addValue("application/json", forHTTPHeaderField: "Accept")
        
        case .getGameRule(gameId: let gameId, playType: let playType):
            var urlComponents = URLComponents(string: request.url!.absoluteString)!
            let queryItems: [URLQueryItem] = [
                URLQueryItem(name: "gameId", value: "\(gameId)"),
                URLQueryItem(name: "playType", value: "\(playType)")
            ]
            
            urlComponents.queryItems = queryItems
            request = URLRequest(url: urlComponents.url!)
                 
        case .getFilterGameNameList:
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        case .getFilterGameTableList(let gameId):
            parameters["gameId"] = gameId
            request = try encoding.encode(request, with: parameters)
            request.httpMethod = method.rawValue
            request.addValue("application/json", forHTTPHeaderField: "Accept")
            
        case .getFilterCurrencyList:
            request.addValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        
        request.setHeader()
        return request
    }
}
