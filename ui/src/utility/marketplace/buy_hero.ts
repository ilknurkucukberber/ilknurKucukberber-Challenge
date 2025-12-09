import { Transaction } from "@mysten/sui/transactions";

export const buyHero = (
  packageId: string,
  listHeroId: string,
  priceInSui: string
) => {
  const tx = new Transaction()

  // 1 SUI = 1 Milyar MIST
  const priceInMist = BigInt(parseFloat(priceInSui) * 1_000_000_000);

  // Ödeme için parayı bölüyoruz
  const [paymentCoin] = tx.splitCoins(tx.gas, [tx.pure.u64(priceInMist)]);

  tx.moveCall({
    target: `${packageId}::marketplace::buy_hero`,
    arguments: [
      tx.object(listHeroId),
      paymentCoin,
    ],
  });

  return tx
}