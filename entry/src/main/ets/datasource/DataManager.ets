import { common } from "@kit.AbilityKit";
import { distributedKVStore } from "@kit.ArkData";
import { BusinessError } from "@kit.BasicServicesKit";

const KEY_PREFIX = 'otp-config--';

export class DataManager {
  private static instance: DataManager;
  private storeId: string = 'config_store'
  private kvManager: distributedKVStore.KVManager | null = null;
  private kvStore: distributedKVStore.SingleKVStore | null = null;
  private initPromise: Promise<void> | null = null;

  public init(context: common.UIAbilityContext): Promise<void> {
    if (!this.initPromise) {
      this.initPromise = this.doInit(context);
    }
    return this.initPromise;
  }

  private async doInit(context: common.UIAbilityContext): Promise<void> {
    const kvManagerConfig: distributedKVStore.KVManagerConfig = {
      context: context,
      bundleName: 'io.github.thescenery.easyotp'
    };
    try {
      // 创建KVManager实例
      this.kvManager = distributedKVStore.createKVManager(kvManagerConfig);
      console.info('Succeeded in creating KVManager.');
      // 继续创建获取数据库
    } catch (e) {
      let error = e as BusinessError;
      console.error(`Failed to create KVManager. Code:${error.code},message:${error.message}`);
    }
    await this.initKvStore();
  }

  private async ensureReady(): Promise<distributedKVStore.SingleKVStore> {
    if (this.initPromise) {
      await this.initPromise;
    }
    if (!this.kvStore) {
      throw new Error("kvStore not initalized");
    }
    return this.kvStore;
  }

  public static getInstance() {
    if (!DataManager.instance) {
      DataManager.instance = new DataManager();
    }
    return DataManager.instance;
  }

  public async getAll() {
    const store = await this.ensureReady();
    const entries = await store.getEntries(KEY_PREFIX);
    return entries.map((entry) => entry.value.type === distributedKVStore.ValueType.STRING ?
      entry.value.value as string : "")
  }

  public async put(key: string, value: string) {
    const store = await this.ensureReady();
    return store.put(this.formatKey(key), value);
  }

  public async delete(key: string) {
    const store = await this.ensureReady();
    return store.delete(this.formatKey(key));
  }

  private formatKey(key: string) {
    return `${KEY_PREFIX}${key}`;
  }

  private async initKvStore() {
    try {
      if (!this.kvManager) {
        throw new Error("kvManager not initalized")
      }
      const options: distributedKVStore.Options = {
        createIfMissing: true,
        encrypt: true,
        autoSync: false,
        securityLevel: distributedKVStore.SecurityLevel.S4
      };
      this.kvStore = await this.kvManager.getKVStore<distributedKVStore.SingleKVStore>(this.storeId, options);
      console.info("kv store has created");
    } catch (e) {
      let error = e as BusinessError;
      console.error(`An unexpected error occurred. Code:${error.code},message:${error.message}`);
    }
  }
}