//
// Copyright (C) Schweizerische Bundesbahnen SBB, 2025.
//

import SwiftUI

public struct SBBOnboardingWrapperCardView<Content: View>: View {
    
    private let image: Image
    private let title: Text
    private let content: Content
    private let buttonLabel: LocalizedStringKey?
    private let buttonAction: (() -> Void)?
    private let size: CGSize?
    private let canBeTried: Bool
    private let onNext: (() -> Void)?
    @Binding private var showTrySheet: Bool
    
    @Environment(\.horizontalSizeClass) private var horizontalSizeClass
    @Environment(\.verticalSizeClass) private var verticalSizeClass
    @Environment(\.sizeCategory) private var sizeCategory
    
    private let contentWidthLandscape: CGFloat?
    private let buttonWidthLandscape: CGFloat?
    
    private let scrollViewHeight: CGFloat?
    
    public init(image: Image, title: Text, size: CGSize? = nil, showTrySheet: Binding<Bool>, onNext: @escaping () -> Void, @ViewBuilder content: () -> Content) {
        self.image = image
        self.title = title
        self.content = content()
        self.buttonLabel = nil
        self.buttonAction = nil
        self.size = size
        self.canBeTried = true
        self._showTrySheet = showTrySheet
        self.onNext = onNext
        
        self.contentWidthLandscape = size?.width != nil ? 3 * size!.width / 4 : nil
        self.buttonWidthLandscape = size?.width != nil ? size!.width / 4 : nil
        self.scrollViewHeight = size?.width != nil ? size!.height - 54 - 16 : nil
    }
    
    /// - Parameters:
    ///   - buttonLabel: The label of the primary button.
    ///   - buttonAction: The action of the primary button.
    ///   - onNext: The action of the "next" button. If `nil`, the "next" button is not shown and the primary button is the only one.
    public init(image: Image, title: Text, size: CGSize? = nil, buttonLabel: LocalizedStringKey? = nil, buttonAction: (() -> Void)? = nil, onNext: (() -> Void)? = nil, @ViewBuilder content: () -> Content) {
        self.image = image
        self.title = title
        self.content = content()
        self.buttonLabel = buttonLabel
        self.buttonAction = buttonAction
        self.size = size
        self.canBeTried = false
        self._showTrySheet = .constant(false)
        self.onNext = onNext
        
        self.contentWidthLandscape = size?.width != nil ? 3 * size!.width / 4 : nil
        self.buttonWidthLandscape = size?.width != nil ? size!.width / 4 : nil
        self.scrollViewHeight = size?.width != nil ? size!.height - 54 - 16 : nil
    }
    
    @ViewBuilder
    private var imageView: some View {
        if !sizeCategory.isAccessibilityCategory {
            GeometryReader { geometry in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: geometry.size.width, height: geometry.size.height, alignment: .center)
                    .clipped()
                    .accessibility(hidden: true)
            }
        } else {
            Rectangle()
                .foregroundColor(Color.sbbColor(.background))
        }
    }
    
    private var nextButton: some View {
        Button(action: {
            withAnimation {
                onNext?()
            }
            UIAccessibility.post(notification: .screenChanged, argument: nil)   // reset voiceover focus (to the current card)
        }) {
            Text("next".localized)
        }
        .buttonStyle(SBBSecondaryButtonStyle(sizeToFit: !sizeCategory.isAccessibilityCategory && self.horizontalSizeClass == .compact && self.verticalSizeClass == .regular))
    }
    
    private var tryButton: some View {
        Button(action: {
            withAnimation {
                showTrySheet = true
            }
        }) {
            Text("try".localized)
        }
        .buttonStyle(SBBPrimaryButtonStyle(sizeToFit: !sizeCategory.isAccessibilityCategory && self.horizontalSizeClass == .compact && self.verticalSizeClass == .regular))
    }
    
    private var contentView: some View {
        VStack(spacing: 16) {
            title
                .font(.sbbBold(size: sizeCategory.isAccessibilityCategory ? 20 : 30))
                .foregroundColor(Color.sbbColor(.textBlack))
                .minimumScaleFactor(0.1)
                .multilineTextAlignment(.center)
                .accessibility(addTraits: .isHeader)
            content
                .sbbFont(.medium_light)
                .multilineTextAlignment(.center)
                .minimumScaleFactor(0.1)
        }
    }
    
    @ViewBuilder
    private var dynamicPortraitContentView: some View {
        if sizeCategory.isAccessibilityCategory {
            ScrollView(showsIndicators: false) {
                contentView
                    .padding(.top, 24)
                    .padding(.bottom, 32 + (sizeCategory.isAccessibilityCategory ? 108 : 54))
            }
            .frame(height: scrollViewHeight)
        } else {
            contentView
                .padding(.top, 24)
                .padding(.bottom, 32 + (sizeCategory.isAccessibilityCategory ? 108 : 54))
        }
    }
    
    private var portraitView: some View {
        ZStack(alignment: .bottom) {
            VStack {
                imageView
                Spacer()
            }
            
            HStack(spacing: 0) {
                Spacer()
                ZStack(alignment: .bottom) {
                    dynamicPortraitContentView
                    
                    if sizeCategory.isAccessibilityCategory {
                        VStack(spacing: 8) {
                            if canBeTried {
                                tryButton
                            } else if let buttonLabel {
                                Button(action: {
                                    if let buttonAction {
                                        buttonAction()
                                    }
                                }) {
                                    Text(buttonLabel)
                                }
                                .buttonStyle(SBBPrimaryButtonStyle(sizeToFit: onNext != nil && !sizeCategory.isAccessibilityCategory && self.horizontalSizeClass == .compact && self.verticalSizeClass == .regular))
                            }
                            if onNext != nil {
                                nextButton
                            }
                        }
                        .padding(.bottom, 16)
                    } else {
                        HStack {
                            if canBeTried {
                                tryButton
                                Spacer()
                            } else if let buttonLabel {
                                Button(action: {
                                    if let buttonAction {
                                        buttonAction()
                                    }
                                }) {
                                    Text(buttonLabel)
                                }
                                .buttonStyle(SBBPrimaryButtonStyle(sizeToFit: onNext != nil && !sizeCategory.isAccessibilityCategory && self.horizontalSizeClass == .compact && self.verticalSizeClass == .regular))
                            }
                            if onNext != nil {
                                nextButton
                            }
                        }
                        .padding(.bottom, 16)
                    }
                }
                Spacer()
            }
            .padding(.horizontal, 32)
            .foregroundColor(.sbbColor(.textBlack))
            .background(Color.sbbColor(.viewBackground))
            .cornerRadius(16, corners: [.topLeft, .topRight])
            .shadow(color: Color.sbbColor(.tabshadow), radius: 20, x: 0, y: 0)
            .mask(Rectangle().padding(.top, -50))
        }
    }
    
    @ViewBuilder
    private var dynamicLandscapeContentView: some View {
        if sizeCategory.isAccessibilityCategory {
            ScrollView(showsIndicators: false) {
                contentView
                    .padding(.top, 24)
                    .padding(.bottom, 32)
            }
            .frame(height: scrollViewHeight)
            .padding(.horizontal, 48)
        } else {
            contentView
                .padding(.top, 24)
                .padding(.bottom, 32)
                .padding(.horizontal, 48)
        }
    }
    
    private var landscapeView: some View {
        ZStack(alignment: .bottom) {
            VStack {
                imageView
                Spacer()
            }
            
            HStack(spacing: 0) {
                Spacer()
                
                HStack(spacing: 0) {
                    dynamicLandscapeContentView
                        .frame(width: contentWidthLandscape)
                    
                    VStack(spacing: 16) {
                        if canBeTried {
                            tryButton
                        } else if let buttonLabel {
                            Button(action: {
                                if let buttonAction {
                                    buttonAction()
                                }
                            }) {
                                Text(buttonLabel)
                            }
                            .buttonStyle(SBBPrimaryButtonStyle(sizeToFit: false))
                        }
                        if onNext != nil {
                            nextButton
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.trailing, 24)
                }
                Spacer()
            }
            .foregroundColor(.sbbColor(.textBlack))
            .background(Color.sbbColor(.viewBackground))
            .cornerRadius(16, corners: [.topLeft, .topRight])
            .shadow(color: Color.sbbColor(.tabshadow), radius: 20, x: 0, y: 0)
            .mask(Rectangle().padding(.top, -50))
        }
    }
    
    public var body: some View {
        Group {
            if self.horizontalSizeClass == .compact && self.verticalSizeClass == .regular {
                portraitView
                    .edgesIgnoringSafeArea([.top, .horizontal])
            } else {
                landscapeView
                    .edgesIgnoringSafeArea(.all)
            }
        }
        
        .background(Color.sbbColor(.viewBackground).edgesIgnoringSafeArea(.all))
    }
}

#Preview("Without try function") {
    SBBOnboardingWrapperCardView(image: Image("Onboarding_Card1"), title: Text("Title"), onNext: { }) {
        Text("This is the content of the card")
    }
}

#Preview("With button, without next") {
    SBBOnboardingWrapperCardView(image: Image("Onboarding_Card1"), title: Text("Title"), buttonLabel: "Button", buttonAction: { }) {
        Text("This is the content of the card")
    }
}

#Preview("With try function") {
    SBBOnboardingWrapperCardView(image: Image("Onboarding_Card1"), title: Text("Title"), showTrySheet: .constant(false), onNext: { }) {
        Text("This is the content of the card")
    }
}
