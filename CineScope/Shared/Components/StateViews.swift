import SwiftUI

struct CineScopeBackButtonModifier: ViewModifier {
    @Environment(\.dismiss) private var dismiss

    func body(content: Content) -> some View {
        content
            .navigationBarBackButtonHidden(true)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button {
                        dismiss()
                    } label: {
                        Label("Back", systemImage: "chevron.left")
                    }
                }
            }
    }
}

struct LoadingStateView: View {
    var body: some View {
        VStack {
            Spacer()
            ProgressView()
                .progressViewStyle(.circular)
                .tint(CineScopeTheme.primary)
                .scaleEffect(1.2)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct EmptyStateView: View {
    let message: String
    var systemImage: String = "film.stack"

    var body: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: systemImage)
                .font(.system(size: 44, weight: .regular))
                .foregroundColor(CineScopeTheme.textSecondary)
            Text(message)
                .font(.subheadline)
                .foregroundColor(CineScopeTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 32)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct ErrorStateView: View {
    let error: AppError
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            Spacer()
            Image(systemName: error.iconName)
                .font(.system(size: 48, weight: .regular))
                .foregroundColor(CineScopeTheme.primary)

            if let title = error.title {
                Text(title)
                    .font(.title3.weight(.semibold))
                    .foregroundColor(CineScopeTheme.textPrimary)
                    .multilineTextAlignment(.center)
            }

            Text(error.message)
                .font(.subheadline)
                .foregroundColor(CineScopeTheme.textSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)

            Button("Retry", systemImage: "arrow.clockwise", action: onRetry)
                .buttonStyle(.borderedProminent)
                .tint(CineScopeTheme.primary)
                .padding(.top, 8)
            Spacer()
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct PaginationLoadingFooter: View {
    var body: some View {
        HStack(spacing: 10) {
            ProgressView()
                .tint(CineScopeTheme.primary)
            Text("Loading more...")
                .font(.caption)
                .foregroundColor(CineScopeTheme.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
    }
}

struct PaginationErrorFooter: View {
    let error: AppError
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 10) {
            Text(error.message)
                .font(.caption)
                .foregroundColor(CineScopeTheme.onErrorContainer)
                .multilineTextAlignment(.center)

            Button("Retry", action: onRetry)
                .buttonStyle(.bordered)
                .tint(CineScopeTheme.onErrorContainer)
        }
        .frame(maxWidth: .infinity)
        .padding(14)
        .background(CineScopeTheme.errorContainer)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }
}
