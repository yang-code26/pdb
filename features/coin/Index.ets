export { add } from './src/main/ets/utils/Calc';

export { Coin } from './src/main/ets/views/Coin'

// 全局金币余额状态：首页/跑步/社区共用同一实例，避免各自缓存导致显示不一致
export { CoinStore } from './src/main/ets/common/CoinStore'
