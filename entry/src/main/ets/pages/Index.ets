import { router } from '@kit.ArkUI';
import { Book, CATEGORIES, filterBooks, findBookById, formatTime } from '../model/Book';
import { AudioService, AudioSnapshot } from '../service/AudioService';
import { BookCard } from '../components/BookCard';

const SPEED_OPTIONS: number[] = [1.0, 1.25, 1.5, 2.0];
const SLEEP_OPTIONS: number[] = [0, 15, 30, 45];

/**
 * 首页：书目列表 + 分类筛选 + 搜索 + 底部试听播放器。
 * 收藏与最近播放用 AppStorage 持久化，重启不丢失。
 */
@Entry
@Component
struct Index {
  @State selectedCategory: string = '全部';
  @State keyword: string = '';
  @State books: Book[] = filterBooks('全部', '');
  @State snapshot: AudioSnapshot = AudioService.getInstance().getSnapshot();
  @State sleepMinutes: number = 0;
  @StorageLink('favoriteBookIds') favoriteIds: string[] = [];
  @StorageLink('recentBookIds') recentIds: string[] = [];

  aboutToAppear(): void {
    AudioService.getInstance().onSnapshot((snapshot: AudioSnapshot) => {
      this.snapshot = snapshot;
    });
  }

  private refreshBooks(): void {
    this.books = filterBooks(this.selectedCategory, this.keyword);
  }

  private currentBook(): Book | undefined {
    return findBookById(this.snapshot.bookId);
  }

  private isFavorite(bookId: string): boolean {
    return this.favoriteIds.includes(bookId);
  }

  private toggleFavorite(bookId: string): void {
    if (this.isFavorite(bookId)) {
      this.favoriteIds = this.favoriteIds.filter((id: string) => id !== bookId);
    } else {
      this.favoriteIds = [...this.favoriteIds, bookId];
    }
  }

  private async preview(book: Book): Promise<void> {
    // 记录最近试听：去重后置顶，最多保留 20 条。
    const rest = this.recentIds.filter((id: string) => id !== book.id);
    this.recentIds = [book.id, ...rest].slice(0, 20);
    await AudioService.getInstance().toggle(book);
  }

  private nextSpeed(): void {
    const index = SPEED_OPTIONS.indexOf(this.snapshot.speed);
    const next = SPEED_OPTIONS[(index + 1) % SPEED_OPTIONS.length];
    AudioService.getInstance().setSpeed(next);
  }

  private nextSleepTimer(): void {
    const index = SLEEP_OPTIONS.indexOf(this.sleepMinutes);
    this.sleepMinutes = SLEEP_OPTIONS[(index + 1) % SLEEP_OPTIONS.length];
    AudioService.getInstance().setSleepTimer(this.sleepMinutes);
  }

  build() {
    Column() {
      // 标题栏
      Column({ space: 2 }) {
        Text('龙吟听书 · 有声试听')
          .fontSize(22)
          .fontWeight(FontWeight.Bold)
          .fontColor('#1A1A1A')
        Text('先听 5 分钟，再决定追不追')
          .fontSize(13)
          .fontColor('#6B7280')
      }
      .width('100%')
      .alignItems(HorizontalAlign.Start)
      .padding({ left: 16, right: 16, top: 16, bottom: 8 })

      // 搜索框
      Search({ placeholder: '搜书名、作者或主播', value: this.keyword })
        .width('calc(100% - 32vp)')
        .height(40)
        .backgroundColor('#F3F4F6')
        .borderRadius(20)
        .onChange((value: string) => {
          this.keyword = value;
          this.refreshBooks();
        })

      // 分类筛选
      Scroll() {
        Row({ space: 8 }) {
          ForEach(CATEGORIES, (category: string) => {
            Text(category)
              .fontSize(14)
              .fontColor(this.selectedCategory === category ? Color.White : '#374151')
              .padding({ left: 14, right: 14, top: 7, bottom: 7 })
              .backgroundColor(this.selectedCategory === category ? '#1A1A1A' : '#F3F4F6')
              .borderRadius(16)
              .onClick(() => {
                this.selectedCategory = category;
                this.refreshBooks();
              })
          }, (category: string) => category)
        }
        .padding({ left: 16, right: 16 })
      }
      .scrollable(ScrollDirection.Horizontal)
      .scrollBar(BarState.Off)
      .margin({ top: 10, bottom: 6 })

      // 书目列表
      if (this.books.length === 0) {
        Column({ space: 8 }) {
          Text('没有找到匹配的书')
            .fontSize(16)
            .fontColor('#374151')
          Text('换个分类或关键词试试')
            .fontSize(13)
            .fontColor('#9CA3AF')
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Center)
      } else {
        List({ space: 12 }) {
          ForEach(this.books, (book: Book) => {
            ListItem() {
              BookCard({
                book: book,
                isPlaying: this.snapshot.bookId === book.id && this.snapshot.state === 'playing',
                isFavorite: this.isFavorite(book.id),
                onPreview: () => {
                  this.preview(book);
                },
                onOpenDetail: () => {
                  router.pushUrl({ url: 'pages/Detail', params: { bookId: book.id } });
                },
                onToggleFavorite: () => {
                  this.toggleFavorite(book.id);
                }
              })
            }
          }, (book: Book) => book.id)
        }
        .layoutWeight(1)
        .width('100%')
        .padding({ left: 16, right: 16, top: 6, bottom: 12 })
        .scrollBar(BarState.Off)
      }

      // 底部播放器：有当前书目时才显示
      if (this.currentBook()) {
        Column({ space: 6 }) {
          Row({ space: 10 }) {
            Text(this.currentBook()!.title)
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .fontColor('#1A1A1A')
              .layoutWeight(1)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
            Text(this.snapshot.state === 'loading' ? '加载中…'
              : this.snapshot.state === 'error' ? '播放失败，点试听重试'
              : `${formatTime(this.snapshot.positionMs)} / ${formatTime(this.snapshot.durationMs)}`)
              .fontSize(12)
              .fontColor('#6B7280')
          }

          Slider({
            value: this.snapshot.durationMs > 0
              ? this.snapshot.positionMs / this.snapshot.durationMs * 100 : 0,
            min: 0,
            max: 100
          })
            .selectedColor('#C0392B')
            .blockColor('#C0392B')
            .onChange((value: number, mode: SliderChangeMode) => {
              if (mode === SliderChangeMode.End && this.snapshot.durationMs > 0) {
                AudioService.getInstance().seekTo(value / 100 * this.snapshot.durationMs);
              }
            })

          Row({ space: 18 }) {
            Text('⏪ 15秒')
              .fontSize(14)
              .fontColor('#374151')
              .onClick(() => AudioService.getInstance().seekBy(-15000))
            Text(this.snapshot.state === 'playing' ? '⏸ 暂停' : '▶ 播放')
              .fontSize(16)
              .fontWeight(FontWeight.Medium)
              .fontColor('#C0392B')
              .onClick(() => {
                const book = this.currentBook();
                if (book) {
                  this.preview(book);
                }
              })
            Text('15秒 ⏩')
              .fontSize(14)
              .fontColor('#374151')
              .onClick(() => AudioService.getInstance().seekBy(15000))
            Text(`${this.snapshot.speed.toFixed(2).replace(/0$/, '')}×`)
              .fontSize(14)
              .fontColor('#374151')
              .onClick(() => this.nextSpeed())
            Text(this.sleepMinutes === 0 ? '定时关' : `定时 ${this.sleepMinutes}分`)
              .fontSize(14)
              .fontColor(this.sleepMinutes === 0 ? '#374151' : '#C0392B')
              .onClick(() => this.nextSleepTimer())
          }
          .justifyContent(FlexAlign.Center)
        }
        .width('100%')
        .padding({ left: 16, right: 16, top: 10, bottom: 14 })
        .backgroundColor(Color.White)
        .shadow({ radius: 12, color: '#1A000000', offsetY: -2 })
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F9FAFB')
  }
}
