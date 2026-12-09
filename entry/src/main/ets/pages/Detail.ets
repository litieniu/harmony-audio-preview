import { router } from '@kit.ArkUI';
import { Book, findBookById } from '../model/Book';
import { AudioService, AudioSnapshot } from '../service/AudioService';

interface DetailParams {
  bookId: string;
}

/**
 * 详情页：四段式介绍（作品亮点 / 演播点评 / 为什么推荐 / 收听建议）
 * 加试听入口，帮助听众在追书前做决策，不编造具体剧情细节。
 */
@Entry
@Component
struct Detail {
  @State book: Book | undefined = undefined;
  @State snapshot: AudioSnapshot = AudioService.getInstance().getSnapshot();
  @StorageLink('favoriteBookIds') favoriteIds: string[] = [];

  aboutToAppear(): void {
    const params = router.getParams() as DetailParams;
    if (params && params.bookId) {
      this.book = findBookById(params.bookId);
    }
    AudioService.getInstance().onSnapshot((snapshot: AudioSnapshot) => {
      this.snapshot = snapshot;
    });
  }

  private isFavorite(): boolean {
    return this.book ? this.favoriteIds.includes(this.book.id) : false;
  }

  private toggleFavorite(): void {
    if (!this.book) {
      return;
    }
    const bookId = this.book.id;
    if (this.isFavorite()) {
      this.favoriteIds = this.favoriteIds.filter((id: string) => id !== bookId);
    } else {
      this.favoriteIds = [...this.favoriteIds, bookId];
    }
  }

  @Builder
  Section(title: string, content: string) {
    Column({ space: 6 }) {
      Text(title)
        .fontSize(16)
        .fontWeight(FontWeight.Medium)
        .fontColor('#1A1A1A')
      Text(content)
        .fontSize(14)
        .lineHeight(22)
        .fontColor('#374151')
    }
    .width('100%')
    .alignItems(HorizontalAlign.Start)
    .padding(14)
    .backgroundColor(Color.White)
    .borderRadius(12)
  }

  build() {
    Column() {
      Row({ space: 12 }) {
        Text('‹ 返回')
          .fontSize(16)
          .fontColor('#374151')
          .onClick(() => router.back())
        Text('作品详情')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1A1A')
      }
      .width('100%')
      .padding({ left: 16, right: 16, top: 16, bottom: 10 })

      if (!this.book) {
        Column({ space: 8 }) {
          Text('没有找到这本书')
            .fontSize(16)
            .fontColor('#374151')
          Text('可能已下架，返回列表看看其他书吧')
            .fontSize(13)
            .fontColor('#9CA3AF')
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        Scroll() {
          Column({ space: 12 }) {
            // 头部信息
            Row({ space: 14 }) {
              Stack() {
                Text(this.book.title.substring(0, 1))
                  .fontSize(36)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(Color.White)
              }
              .width(84)
              .height(110)
              .backgroundColor(this.book.coverColor)
              .borderRadius(10)

              Column({ space: 5 }) {
                Text(this.book.title)
                  .fontSize(21)
                  .fontWeight(FontWeight.Bold)
                  .fontColor('#1A1A1A')
                Text(`${this.book.author} 著 · ${this.book.narrator} 演播`)
                  .fontSize(14)
                  .fontColor('#6B7280')
                Text(`${this.book.category} · ${this.book.totalDuration}`)
                  .fontSize(13)
                  .fontColor('#6B7280')
                Text(`评分 ${this.book.rating.toFixed(1)}`)
                  .fontSize(14)
                  .fontColor('#B7791F')
              }
              .layoutWeight(1)
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .padding(14)
            .backgroundColor(Color.White)
            .borderRadius(12)

            // 剧情速览
            Column({ space: 6 }) {
              Text('剧情速览')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#1A1A1A')
              Text(this.book.synopsis)
                .fontSize(14)
                .lineHeight(22)
                .fontColor('#374151')
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)
            .padding(14)
            .backgroundColor('#FFF7ED')
            .borderRadius(12)

            this.Section('作品亮点', this.book.highlights)
            this.Section('演播点评', this.book.narrationReview)
            this.Section('为什么推荐', this.book.whyRecommend)
            this.Section('收听建议', this.book.listeningTips)
          }
          .padding({ left: 16, right: 16, bottom: 16 })
        }
        .layoutWeight(1)
        .scrollBar(BarState.Off)

        // 底部操作栏
        Row({ space: 12 }) {
          Button(this.isFavorite() ? '★ 已收藏' : '☆ 收藏')
            .fontSize(15)
            .height(46)
            .backgroundColor('#F3F4F6')
            .fontColor('#374151')
            .borderRadius(23)
            .onClick(() => this.toggleFavorite())
          Button(
            this.snapshot.bookId === this.book.id && this.snapshot.state === 'playing'
              ? '⏸ 暂停试听' : '▶ 5 分钟试听'
          )
            .fontSize(16)
            .height(46)
            .layoutWeight(1)
            .backgroundColor('#C0392B')
            .fontColor(Color.White)
            .borderRadius(23)
            .onClick(() => {
              if (this.book) {
                AudioService.getInstance().toggle(this.book);
              }
            })
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 10, bottom: 16 })
        .backgroundColor(Color.White)
        .shadow({ radius: 12, color: '#1A000000', offsetY: -2 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F9FAFB')
  }
}
