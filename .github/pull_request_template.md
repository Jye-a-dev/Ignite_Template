## Mô tả thay đổi

<!-- Tóm tắt ngắn gọn mục đích của PR và những điểm chính đã chỉnh sửa -->

## Checklist kiểm tra trước khi merge

- [ ] Code tuân thủ kiến trúc Ignite declarative DSL (`Site`, `StaticPage`, `Layout`, `@HTMLBuilder`)
- [ ] Không ghép chuỗi HTML/CSS thủ công, không dùng `!` force unwrap hoặc `as!` force cast
- [ ] Đã chạy `npm run type-check` (`swift build`) không lỗi
- [ ] Đã chạy `npm run lint` (`swiftlint lint --strict`) không lỗi hoặc cảnh báo
- [ ] Đã chạy `npm run build` thành công và kiểm tra output trong `Build/`
- [ ] Commit messages tuân thủ Conventional Commits (`feat:`, `fix:`, `chore:`, `docs:`, ...)
