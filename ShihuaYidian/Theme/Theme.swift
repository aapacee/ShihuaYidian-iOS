import SwiftUI

// MARK: - 品牌色板（参考「易捷加油 / 石化易电」小程序）
enum Brand {
    static let blue = Color(red: 0.00, green: 0.36, blue: 0.72)
    static let deepBlue = Color(red: 0.00, green: 0.22, blue: 0.48)
    static let lightBlue = Color(red: 0.91, green: 0.96, blue: 1.00)
    static let red = Color(red: 0.89, green: 0.10, blue: 0.16)
    static let lightRed = Color(red: 1.00, green: 0.94, blue: 0.94)
    static let orange = Color(red: 1.00, green: 0.51, blue: 0.13)
    static let green = Color(red: 0.05, green: 0.68, blue: 0.42)
    static let ink = Color(red: 0.11, green: 0.14, blue: 0.20)
    static let sub = Color(red: 0.47, green: 0.52, blue: 0.59)
    static let line = Color(red: 0.91, green: 0.93, blue: 0.95)
    static let bg = Color(red: 0.96, green: 0.97, blue: 0.98)
    static let card = Color.white
}

// MARK: - 通用组件
struct CardBox<Content: View>: View {
    let padding: CGFloat
    @ViewBuilder var content: Content

    init(padding: CGFloat = 14, @ViewBuilder content: () -> Content) {
        self.padding = padding
        self.content = content()
    }

    var body: some View {
        content
            .padding(padding)
            .background(Brand.card)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: Color.black.opacity(0.035), radius: 8, x: 0, y: 3)
    }
}

struct TagPill: View {
    let text: String
    var tint: Color = Brand.blue
    var filled: Bool = false

    var body: some View {
        Text(text)
            .font(.system(size: 10.5, weight: .medium))
            .foregroundColor(filled ? .white : tint)
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(
                RoundedRectangle(cornerRadius: 4, style: .continuous)
                    .fill(filled ? tint : tint.opacity(0.08))
            )
    }
}

struct SectionTitle: View {
    let title: String
    var subtitle: String? = nil

    var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            RoundedRectangle(cornerRadius: 2)
                .fill(Brand.red)
                .frame(width: 3, height: 15)
            Text(title)
                .font(.system(size: 17, weight: .semibold))
                .foregroundColor(Brand.ink)
            if let subtitle = subtitle {
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundColor(Brand.sub)
            }
            Spacer()
        }
    }
}

struct PrimaryButton: View {
    let title: String
    var color: Color = Brand.red
    var height: CGFloat = 46
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 15.5, weight: .semibold))
                .foregroundColor(.white)
                .frame(maxWidth: .infinity, minHeight: height)
                .background(
                    LinearGradient(colors: [color, color.opacity(0.84)],
                                   startPoint: .top, endPoint: .bottom)
                )
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
        }
        .buttonStyle(.plain)
    }
}

struct InfoRow: View {
    let icon: String
    let title: String
    var value: String? = nil
    var showArrow: Bool = true
    var action: (() -> Void)? = nil

    var body: some View {
        Button {
            action?()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 15))
                    .foregroundColor(Brand.blue)
                    .frame(width: 22)
                Text(title)
                    .font(.system(size: 14))
                    .foregroundColor(Brand.ink)
                Spacer()
                if let value = value {
                    Text(value)
                        .font(.system(size: 13))
                        .foregroundColor(Brand.sub)
                        .lineLimit(1)
                }
                if showArrow {
                    Image(systemName: "chevron.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(Color.gray.opacity(0.5))
                }
            }
            .padding(.vertical, 11)
        }
        .buttonStyle(.plain)
        .disabled(action == nil)
    }
}

// 中国石化风格圆标（纯 SwiftUI 绘制，避免外部图片依赖）
struct SinopecMark: View {
    var size: CGFloat = 26
    var colorful: Bool = true

    var body: some View {
        ZStack {
            Circle()
                .stroke(colorful ? Brand.red : .white, lineWidth: size * 0.13)
                .frame(width: size, height: size)
            RoundedRectangle(cornerRadius: 1)
                .fill(colorful ? Brand.blue : .white)
                .frame(width: size * 0.17, height: size * 0.62)
            HStack(spacing: size * 0.10) {
                ForEach(0..<3, id: \.self) { _ in
                    RoundedRectangle(cornerRadius: 1)
                        .fill(colorful ? Brand.blue : .white)
                        .frame(width: size * 0.12, height: size * 0.30)
                }
            }
        }
        .frame(width: size, height: size)
    }
}

extension View {
    func cardBackground() -> some View {
        self.background(Brand.card)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: Color.black.opacity(0.035), radius: 8, x: 0, y: 3)
    }
}
