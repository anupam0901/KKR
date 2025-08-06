//
//  WheelView.swift
//  KKDollar-iOS
//
//  Created by lyborey on 18/9/24.
//

import SwiftUI
import AVFoundation
import Kingfisher

struct WheelView<Data, ID, Label, Images>: View where Data: RandomAccessCollection, ID: Hashable, Label: View, Images: View {

    private typealias EnumerationElement = EnumeratedSequence<Data>.Element

    // MARK: - Private Properties

    @Binding var isClick: Bool

    @State private var startingRotation: Double = 0
    @State private var translation: Double = 0
    @State private var isStartedSpinnig: Bool = false
    @State private var blinking: Bool = true
    @State private var player: AVAudioPlayer!

    private let data: Data
    private let idKeypath: KeyPath<Data.Element, ID>
    private let selectedIndex: Int
    private let label: ((Int) -> (Label))?
    private let image: ((Int) -> (Images))?
    private let action: ((Data.Element) -> Void)?
    private let colors: [Color] = [.slice1, .slice2, .slice3, .slice4]

    private var enumeratedData: [EnumerationElement] {
        return Array(data.enumerated())
    }

    private var enumeratedDataIDKeyPath: KeyPath<EnumerationElement, ID> {
        return (\EnumerationElement.element).appending(path: idKeypath)
    }

    private var sliceSize: Angle {
        return .degrees(360 / Double(data.count))
    }
    
    public init(
        _ data: Data,
        selectedIndex: Int,
        label: ((Int) -> (Label))? = nil,
        image: ((Int) -> (Images))? = nil,
        isClick: Binding<Bool> = .constant(false),
        action: ((Data.Element) -> Void)? = nil
    ) where Data.Element: Identifiable, ID == Data.Element.ID {
        self.data = data
        self.selectedIndex = selectedIndex
        self.label = label
        self.image = image
        self._isClick = isClick
        self.idKeypath = \.id
        self.action = action
    }
    
    public init(
        _ data: Data,
        id: KeyPath<Data.Element, ID>,
        selectedIndex: Int,
        label: ((Int) -> (Label))? = nil,
        image: ((Int) -> (Images))? = nil,
        isClick: Binding<Bool> = .constant(false),
        action: ((Data.Element) -> Void)? = nil
    ) {
        self.data = data
        self.idKeypath = id
        self.selectedIndex = selectedIndex
        self.label = label
        self.image = image
        self._isClick = isClick
        self.action = action
    }

    var body: some View {
        GeometryReader { geometry in
            let centerX = geometry.size.width / 2
            let centerY = geometry.size.height / 2
            ZStack {
                Circle()
                    .fill(
                        LinearGradient(stops: [
                            .init(color: Color(hex: "FB7C5F"), location: 0),
                            .init(color: Color(hex: "EA4B2E"), location: 0.5)
                        ], startPoint: .top, endPoint: .bottom)
                    )
                    .shadow(
                        color: Color.black.opacity(0.3),
                            radius: geometry.size.height / 15,
                            x: 0, y: 0)
                
                ForEach(0..<14, id: \.self) { index in
                    let angle = CGFloat(index) * (360 / 14) * .pi / 180 // Convert to radians
                    let dotX = centerX + (centerX-10) * cos(angle)
                    let dotY = centerY + (centerX-10) * sin(angle)
                    
                    Group {
                        if index % 2 == 0 {
                            Image(.blink)
                                .resizable()
                                .frame(width: 40, height: 40)
                                .opacity(blinking ? 0 : 1)
                            Circle().fill(
                                .white
                            )
                            .frame(width: 7, height: 7)
                            .opacity(blinking ? 1 : 0)
                        } else {
                            Image(.blinkYellow)
                                .resizable()
                                .frame(width: 40, height: 40)
                                .opacity(blinking ? 1 : 0)
                            Circle().fill(
                                Color(hex: "F9FE6E")
                            )
                            .frame(width: 7, height: 7)
                            .opacity(blinking ? 0 : 1)
                        }
                    }
                    .animation(
                        Animation.linear(duration: 0.5)
                            .repeatForever(autoreverses: true)
                            .delay(0.2), // Stagger the animations
                        value: blinking
                    )
                    .position(x: dotX, y: dotY)
                }
                Circle()
                    .fill(
                        LinearGradient(stops: [
                            .init(color: Color(hex: "E94D30"), location: 0),
                            .init(color: Color(hex: "ED7A4B"), location: 0.5)
                        ], startPoint: .topLeading, endPoint: .bottomTrailing)
                    )
                    .frame(width: geometry.size.width * 0.85, height: geometry.size.height * 0.85, alignment: .center)
                    .shadow(
                        color: Color.white.opacity(0.3),
                            radius: geometry.size.height / 18,
                            x: 0, y: 0)
                ZStack {
                    ForEach(enumeratedData, id: \.offset) { (index, _) in
                        let color = colors[index % colors.count]
                        let includeOverlap = !(index == data.count - 1)
                        WheelSlice(size: sliceSize, color: color, includeOverlap: includeOverlap, label: {
                            if let label = label {
                                label(index)
                            }
                            
                        }, image: {
                            if let img = image {
                                img(index)
                            }
                        })
                        .rotationEffect(sliceSize * Double(index))
                    }
                    .rotationEffect(.degrees(startingRotation) + .degrees(translation / geometry.size.height * 180))
                    
                        Image(.newCenterImg)
                            .resizable()
                            .scaledToFit()
                         
                    .frame(width: geometry.size.width / 4, height: geometry.size.width / 3, alignment: .center)
                    .offset(y: -7)
                    
                    Circle()
                        .stroke( LinearGradient(stops: [
                            .init(color: Color(hex: "E94D30"), location: 0),
                            .init(color: Color(hex: "ED7A4B"), location: 0.5)
                        ], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 4)
//                    Circle()
//                        .stroke(Color.white, lineWidth: 2)
//                        .padding(5)
                }
                .padding(20)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .onChange(of: isClick) { _ in
                guard !isStartedSpinnig else { return }

                isStartedSpinnig = true
                rotateWheel(
                    predictedEndTranslationHeight: 2000,
                    translationHeight: 600,
                    height: geometry.size.height,
                    selectedIndex: selectedIndex // we can set any index to be selected
                )
            }
            .onAppear {
                withAnimation {
                    blinking.toggle()
                }
            }
        }
        .aspectRatio(1, contentMode: .fit)
    }

    // MARK: - Private Methods

    private func rotateWheel(
        predictedEndTranslationHeight: Double,
        translationHeight: Double,
        height: CGFloat,
        selectedIndex: Int? = nil  // Add selectedIndex here to stop at a specific result
    ) {
        let velocity = abs(predictedEndTranslationHeight - translationHeight) / 400
        let angularTranslation = (predictedEndTranslationHeight / height) * CGFloat(180)
        let desiredEndRotation = startingRotation + angularTranslation * (1 + velocity)
        
        // Find the nearest stop
        var nearestStop = round(desiredEndRotation / sliceSize.degrees) * sliceSize.degrees
        var sliceIndex = (data.count - Int(round(desiredEndRotation.truncatingRemainder(dividingBy: 360) / sliceSize.degrees))) % data.count
        
        // If a specific index is provided, adjust the nearest stop to land on that index
        if let selectedIndex = selectedIndex {
            let newIndex = selectedIndex - sliceIndex
            nearestStop -= sliceSize.degrees * Double(newIndex)
            sliceIndex = selectedIndex
        }
        
        SoundManager.instance.playSound(named: "SpiningSound", ext: "mp3")
        let (animation, duration) = animation(for: velocity)
        
        withAnimation(animation) {
            startingRotation = nearestStop
            translation = 0
        }
        
        DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
            SoundManager.instance.stopSound()
            let index = data.index(data.startIndex, offsetBy: sliceIndex)
            action?(data[index])
            isStartedSpinnig = false
        }
    }
    
    private func animation(for velocity: Double) -> (Animation, Double) {
        let duration = max(velocity, 4)
        return (Animation.easeOut(duration: duration), duration)
    }
}

struct WheelSlice<Label, Images>: View where Label: View, Images: View {

    let label: () -> Label
    let image: () -> Images
    let size: Angle
    let color: Color
    let includeOverlap: Bool

    init(size: Angle, color: Color, includeOverlap: Bool = true, @ViewBuilder label: @escaping () -> Label, @ViewBuilder image: @escaping () -> Images) {
        self.label = label
        self.image = image
        self.size = size
        self.color = color
        self.includeOverlap = includeOverlap
    }

    var body: some View {
        ZStack {
            // Main white slice
            ZStack(alignment: .top) {
                WheelSliceShape(
                    sliceSize: size,
                    includeOverlap: includeOverlap
                )
                .fill(color)
                    label()
                    .padding(.top, 10)
            }
            
            ZStack(alignment: .top) {
                WheelSliceShape(
                    sliceSize: size,
                    includeOverlap: includeOverlap
                )
                .fill(color)
                .frame(height: 160)
                image().padding(.top, 5)
            }
                WheelSliceShape(
                    sliceSize: size,
                    includeOverlap: includeOverlap
                )
                .stroke(Color.red, lineWidth: 0.5)
                .frame(height: 170)
//            KFImage(URL(string: url))
//                .resizable()
//                .scaledToFit()
//                .frame(width: 25, height: 25)
//            WheelSliceShape(
//                sliceSize: size,
//                includeOverlap: false
//            )
//            .stroke(Color.red, lineWidth: 0.2)
            
            WheelSliceShape(
                sliceSize: size,
                includeOverlap: false
            )
            .stroke(Color.red, lineWidth: 1.1)
        }
    }
}
struct WheelSliceShape: Shape {
    let sliceSize: Angle
    let includeOverlap: Bool

    func path(in rect: CGRect) -> Path {
        Path { path in
            // Center of the wheel
            let center = CGPoint(x: rect.midX, y: rect.midY)

            // Outer radius
            let radius = rect.size.height / 2

            // Start and end angles for the slice
            let startAngle = -90 - sliceSize.degrees / 2
            let endAngle = -90 + sliceSize.degrees / 2 + (includeOverlap ? sliceSize.degrees / 4 : 0)

            // Draw the slice
            path.move(to: center)
            path.addArc(
                center: center,
                radius: radius,
                startAngle: .degrees(startAngle),
                endAngle: .degrees(endAngle),
                clockwise: false
            )
            path.closeSubpath()
        }
    }
}
class SoundManager {
    static let instance = SoundManager()

    var player: AVAudioPlayer?

    func playSound(named soundName: String, ext extensionName: String) {
        guard let url = Bundle.main.url(forResource: soundName, withExtension: extensionName) else {
            print("Sound file \(soundName).mp3 not found")
            return
        }
        
        do {
            player = try AVAudioPlayer(contentsOf: url)
            player?.play()
        } catch {
            print("Error playing sound: \(error.localizedDescription)")
        }
    }
    
    func stopSound() {
        player?.stop()
    }
}
