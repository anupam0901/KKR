//
//  VideoManager.swift
//  KKDollar-iOS
//
//  Created by iOSBhadresh on 29/07/25.
//

@MainActor
struct VideoManager {
    private var vm: GameRoomViewModel
    
    init(viewModel: GameRoomViewModel) {
        self.vm = viewModel
    }

    func startVideo(resolution: PBResolution?) {
        self.vm.selectedQuality = resolution
        let resoRoomId = resolution?.roomName ?? self.vm.selectedtable?.tableNo ?? ""
        self.vm.roomId = resoRoomId
        
        if self.vm.userSignatureVideo != nil {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                self.vm.shouldVideoLoad = true
            }
            
        } else {
            TGDataRepository.shared.wsGetUserSignature { response in
                DispatchQueue.main.async {
                    switch response {
                    case .error(let errorResponse):
                        print("❌  error: \(errorResponse.message) (code: \(errorResponse.code))")
                    case .userSignature(let response):
                        print("✅ userSignature response: \(response)")
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                            self.vm.shouldVideoLoad = true
                        }
                        
                    default:
                        print("⚠️ Unexpected payload type :\(response)")
                    }
                }
            }
        }
    }
}
