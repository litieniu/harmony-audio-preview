import { Book } from '../model/Book';

/**
 * 书目卡片：封面色块 + 书名首字、书名/作者/主播、分类与评分、试听按钮。
 * 封面用纯色块，不依赖外部图片，离线也能完整展示。
 */
@Component
export struct BookCard {
  @Prop book: Book;
  @Prop isPlaying: boolean = false;
  @Prop isFavorite: boolean = false;
  onPreview: () => void = () => {};
  onOpenDetail: () => void = () => {};
  onToggleFavorite: () => void = () => {};

  build() {
    Row({ space: 12 }) {
      // 封面色块
      Stack() {
        Text(this.book.title.substring(0, 1))
          .fontSize(28)
          .fontWeight(FontWeight.Bold)
          .fontColor(Color.White)
      }
      .width(64)
      .height(84)
      .backgroundColor(this.book.coverColor)
      .borderRadius(8)
      .onClick(() => this.onOpenDetail())

      Column({ space: 4 }) {
        Row() {
          Text(this.book.title)
            .fontSize(17)
            .fontWeight(FontWeight.Medium)
            .fontColor('#1A1A1A')
            .layoutWeight(1)
            .maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
          Text(this.isFavorite ? '★' : '☆')
            .fontSize(20)
            .fontColor(this.isFavorite ? '#C0392B' : '#9CA3AF')
            .onClick(() => this.onToggleFavorite())
        }

        Text(`${this.book.author} · 主播 ${this.book.narrator}`)
          .fontSize(13)
          .fontColor('#6B7280')
          .maxLines(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })

        Row({ space: 8 }) {
          Text(this.book.category)
            .fontSize(12)
            .fontColor('#C0392B')
            .padding({ left: 6, right: 6, top: 2, bottom: 2 })
            .backgroundColor('#FDECEA')
            .borderRadius(4)
          Text(this.book.totalDuration)
            .fontSize(12)
            .fontColor('#6B7280')
          Text(`评分 ${this.book.rating.toFixed(1)}`)
            .fontSize(12)
            .fontColor('#B7791F')
        }

        Row() {
          Button(this.isPlaying ? '暂停试听' : '▶ 5 分钟试听')
            .fontSize(14)
            .height(34)
            .backgroundColor(this.isPlaying ? '#374151' : '#C0392B')
            .fontColor(Color.White)
            .borderRadius(17)
            .onClick(() => this.onPreview())
          Text('详情')
            .fontSize(14)
            .fontColor('#374151')
            .margin({ left: 14 })
            .onClick(() => this.onOpenDetail())
        }
        .margin({ top: 4 })
      }
      .layoutWeight(1)
      .alignItems(HorizontalAlign.Start)
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 6, color: '#14000000', offsetY: 2 })
  }
}
