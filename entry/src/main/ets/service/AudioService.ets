import { media } from '@kit.MediaKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { Book } from '../model/Book';

const TAG = 'AudioService';

export type PlayState = 'idle' | 'loading' | 'playing' | 'paused' | 'error';

export interface AudioSnapshot {
  state: PlayState;
  bookId: string;
  positionMs: number;
  durationMs: number;
  speed: number;
}

type SnapshotListener = (snapshot: AudioSnapshot) => void;

/**
 * 试听播放器服务：全应用唯一持有 AVPlayer 的地方。
 *
 * 页面只调用 play/pause/seekTo/setSpeed 并订阅状态快照，
 * 不直接操作播放器实例，避免多页面各持一个播放器导致的状态不一致。
 * 睡眠定时到期后自动暂停，定时器归服务层管理，切页面不丢失。
 */
export class AudioService {
  private static instance: AudioService | undefined;
  private player: media.AVPlayer | undefined;
  private listener: SnapshotListener | undefined;
  private sleepTimerId: number = -1;

  private snapshot: AudioSnapshot = {
    state: 'idle',
    bookId: '',
    positionMs: 0,
    durationMs: 0,
    speed: 1.0
  };

  static getInstance(): AudioService {
    if (!AudioService.instance) {
      AudioService.instance = new AudioService();
    }
    return AudioService.instance;
  }

  onSnapshot(listener: SnapshotListener): void {
    this.listener = listener;
    listener(this.snapshot);
  }

  getSnapshot(): AudioSnapshot {
    return this.snapshot;
  }

  private emit(patch: Partial<AudioSnapshot>): void {
    this.snapshot = { ...this.snapshot, ...patch };
    if (this.listener) {
      this.listener(this.snapshot);
    }
  }

  private async ensurePlayer(): Promise<media.AVPlayer> {
    if (this.player) {
      return this.player;
    }
    const player = await media.createAVPlayer();
    player.on('stateChange', async (state: string) => {
      hilog.info(0x0000, TAG, 'AVPlayer state: %{public}s', state);
      if (state === 'prepared') {
        this.emit({ durationMs: player.duration });
        await player.play();
      } else if (state === 'playing') {
        this.emit({ state: 'playing', durationMs: player.duration });
      } else if (state === 'paused') {
        this.emit({ state: 'paused' });
      } else if (state === 'completed') {
        this.emit({ state: 'paused', positionMs: player.duration });
      } else if (state === 'error') {
        this.emit({ state: 'error' });
      }
    });
    player.on('timeUpdate', (positionMs: number) => {
      this.emit({ positionMs });
    });
    player.on('error', (err) => {
      hilog.error(0x0000, TAG, 'AVPlayer error: %{public}s', JSON.stringify(err));
      this.emit({ state: 'error' });
    });
    this.player = player;
    return player;
  }

  /** 播放指定书目的试听；同一本书再次调用则在播放/暂停之间切换。 */
  async toggle(book: Book): Promise<void> {
    try {
      const player = await this.ensurePlayer();
      if (this.snapshot.bookId === book.id && this.snapshot.state === 'playing') {
        await player.pause();
        return;
      }
      if (this.snapshot.bookId === book.id && this.snapshot.state === 'paused'
        && this.snapshot.positionMs > 0) {
        await player.play();
        return;
      }
      this.emit({ state: 'loading', bookId: book.id, positionMs: 0, durationMs: 0 });
      await player.reset();
      player.url = book.previewUrl;
      player.setSpeed(this.speedToMode(this.snapshot.speed));
      await player.prepare();
      // prepared 回调里自动 play，这里不重复调用。
    } catch (err) {
      hilog.error(0x0000, TAG, 'toggle failed: %{public}s', JSON.stringify(err));
      this.emit({ state: 'error' });
    }
  }

  async pause(): Promise<void> {
    if (this.player && this.snapshot.state === 'playing') {
      await this.player.pause();
    }
  }

  /** 跳转到指定位置（毫秒），内部做边界钳制。 */
  async seekTo(positionMs: number): Promise<void> {
    if (!this.player || this.snapshot.durationMs <= 0) {
      return;
    }
    const target = Math.max(0, Math.min(positionMs, this.snapshot.durationMs));
    await this.player.seek(target);
    this.emit({ positionMs: target });
  }

  async seekBy(deltaMs: number): Promise<void> {
    await this.seekTo(this.snapshot.positionMs + deltaMs);
  }

  /** 倍速：1.0 / 1.25 / 1.5 / 2.0，映射到 AVPlayer 的速度档位。 */
  setSpeed(speed: number): void {
    this.emit({ speed });
    if (this.player) {
      this.player.setSpeed(this.speedToMode(speed));
    }
  }

  private speedToMode(speed: number): media.PlaybackSpeed {
    if (speed >= 2.0) {
      return media.PlaybackSpeed.SPEED_FORWARD_2_00_X;
    }
    if (speed >= 1.5) {
      return media.PlaybackSpeed.SPEED_FORWARD_1_50_X;
    }
    if (speed >= 1.25) {
      return media.PlaybackSpeed.SPEED_FORWARD_1_25_X;
    }
    return media.PlaybackSpeed.SPEED_FORWARD_1_00_X;
  }

  /** 睡眠定时：minutes 为 0 表示取消；到期自动暂停。 */
  setSleepTimer(minutes: number): void {
    if (this.sleepTimerId !== -1) {
      clearTimeout(this.sleepTimerId);
      this.sleepTimerId = -1;
    }
    if (minutes <= 0) {
      return;
    }
    this.sleepTimerId = setTimeout(() => {
      hilog.info(0x0000, TAG, 'sleep timer fired, pausing');
      this.pause();
      this.sleepTimerId = -1;
    }, minutes * 60 * 1000);
  }

  async release(): Promise<void> {
    this.setSleepTimer(0);
    if (this.player) {
      await this.player.release();
      this.player = undefined;
    }
    this.emit({ state: 'idle', bookId: '', positionMs: 0, durationMs: 0 });
  }
}
