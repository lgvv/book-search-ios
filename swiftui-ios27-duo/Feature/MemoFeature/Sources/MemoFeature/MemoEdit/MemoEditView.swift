import SwiftUI

import DesignSystem

struct MemoEditView: View {
    let store: MemoEditStore

    @State private var draft = ""
    @State private var didFillSavedText = false
    @FocusState private var isEditorFocused: Bool
    @Environment(\.dynamicTypeSize) private var dynamicTypeSize
    @State private var viewportHeight: CGFloat = 0
    @State private var headerHeight: CGFloat = 0
    @ScaledMetric(relativeTo: .body) private var editorMinHeight: CGFloat = 60

    private var editorHeight: CGFloat {
        guard self.viewportHeight > 0 else { return self.editorMinHeight }
        let remaining = self.viewportHeight - self.headerHeight - DSSpacing.s - DSSpacing.l * 2
        let visible = self.viewportHeight - DSSpacing.l * 2
        return min(max(self.editorMinHeight, remaining), max(visible, 44))
    }

    var body: some View {
        @Bindable var store = self.store

        ScrollView {
            self.content
        }
        .onScrollGeometryChange(for: CGFloat.self) { geometry in
            geometry.containerSize.height
        } action: { _, height in
            self.viewportHeight = height
        }
        .defaultScrollAnchor(.top, for: .initialOffset)
        .defaultScrollAnchor(.bottom, for: .sizeChanges)
        .scrollBounceBehavior(.basedOnSize)
        .scrollDismissesKeyboard(.interactively)
        .dsReadableWidth()
        .background(DSColor.bg)
        .navigationTitle(self.store.state.isNew ? "메모 작성" : "메모 수정")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("저장") {
                    self.save()
                }
                .disabled(!self.store.state.isLoaded || self.store.state.isSaving)
            }
        }
        .onAppear {
            self.store.send(.start)
            self.fillSavedTextIfLoaded()
        }
        .onChange(of: self.store.state.isLoaded) {
            self.fillSavedTextIfLoaded()
        }
        .alert(
            "메모를 불러오지 못했습니다",
            isPresented: $store.isShowingLoadFailure
        ) {
            Button("다시 시도") {
                self.store.send(.retryLoad)
            }
            Button("닫기", role: .cancel) {
                self.store.send(.didDismissLoadFailure)
            }
        } message: {
            Text("저장된 메모가 있는지 확인할 수 없어 저장 버튼을 잠시 잠갔습니다. 다시 시도해 주세요.")
        }
        .alert(
            "저장하지 못했습니다",
            isPresented: $store.isShowingSaveFailure
        ) {
            Button("다시 시도") {
                self.store.send(.didDismissSaveFailure)
                self.save()
            }
            Button("닫기", role: .cancel) {
                self.store.send(.didDismissSaveFailure)
            }
        } message: {
            Text("작성한 내용은 그대로 있습니다. 다시 시도해 주세요.")
        }
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: DSSpacing.s) {
            VStack(alignment: .leading, spacing: DSSpacing.s) {
                Text(self.store.state.book.title)
                    .dsFont(.heading)
                    .foregroundStyle(DSColor.fg)
                    .lineLimit(self.dynamicTypeSize <= .large ? 2 : nil)

                Text("내용을 모두 지우고 저장하면 메모가 삭제됩니다")
                    .dsFont(.caption)
                    .foregroundStyle(DSColor.fgSubtle)
            }
            .fixedSize(horizontal: false, vertical: true)
            .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { height in
                self.headerHeight = height
            }

            self.editor
                .frame(height: self.editorHeight)
        }
        .padding(.top, DSSpacing.l)
        .padding(.horizontal, DSSpacing.l)
        .padding(.bottom, DSSpacing.l)
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var editor: some View {
        TextEditor(text: self.$draft)
            .dsFont(.body)
            .foregroundStyle(DSColor.fg)
            .scrollContentBackground(.hidden)
            .padding(.vertical, DSSpacing.s)
            .padding(.horizontal, DSSpacing.xs)
            .background(DSColor.bgLayer)
            .clipShape(RoundedRectangle(cornerRadius: DSRadius.m))
            .focused(self.$isEditorFocused)
            .autocorrectionDisabled()
            .accessibilityLabel("메모 내용")
            .disabled(!self.store.state.isLoaded)
    }

    private func fillSavedTextIfLoaded() {
        guard self.store.state.isLoaded, !self.didFillSavedText else { return }
        self.didFillSavedText = true
        self.draft = self.store.state.savedText
        self.isEditorFocused = true
    }

    private func save() {
        self.isEditorFocused = false
        self.store.send(.save(self.draft))
    }
}

fileprivate extension MemoEditStore {
    var isShowingLoadFailure: Bool {
        get { self.state.hasLoadFailure }
        set { if !newValue { self.send(.didDismissLoadFailure) } }
    }

    var isShowingSaveFailure: Bool {
        get { self.state.hasSaveFailure }
        set { if !newValue { self.send(.didDismissSaveFailure) } }
    }
}
