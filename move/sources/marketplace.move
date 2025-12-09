#[allow(lint(self_transfer))]
module challenge::marketplace {
    use challenge::hero::{Hero};
    use sui::coin::{Coin};
    use sui::sui::SUI;
    use sui::event;

    public struct ListHero has key, store {
        id: UID,
        nft: Hero,
        price: u64,
        seller: address,
    }

    public struct AdminCap has key, store {
        id: UID
    }

    public struct HeroListed has copy, drop {
        id: ID,
        hero_id: ID,
        price: u64,
        seller: address,
    }

    public struct HeroBought has copy, drop {
        id: ID,
        hero_id: ID,
        price: u64,
        buyer: address,
    }

    const EInvalidPayment: u64 = 0;

    fun init(ctx: &mut TxContext) {
        let admin_cap = AdminCap {
            id: object::new(ctx)
        };
        transfer::public_transfer(admin_cap, ctx.sender());
    }

    // --- TESTLER İÇİN GEREKLİ EKLEMELER ---
    #[test_only]
    public fun test_init(ctx: &mut TxContext) {
        init(ctx);
    }

    public fun listing_price(list_hero: &ListHero): u64 {
        list_hero.price
    }
    // --------------------------------------

    public fun list_hero(nft: Hero, price: u64, ctx: &mut TxContext) {
        let id = object::new(ctx);

        event::emit(HeroListed {
            id: object::uid_to_inner(&id),
            hero_id: object::id(&nft),
            price,
            seller: ctx.sender(),
        });

        let list_hero = ListHero {
            id,
            nft,
            price,
            seller: ctx.sender(),
        };

        transfer::share_object(list_hero);
    }

    public fun buy_hero(list_hero: ListHero, coin: Coin<SUI>, ctx: &mut TxContext) {
        let ListHero { id, nft, price, seller } = list_hero;

        assert!(coin.value() == price, EInvalidPayment);

        let nft_id = object::id(&nft); 
        let buyer = ctx.sender();

        transfer::public_transfer(coin, seller);
        transfer::public_transfer(nft, buyer);

        event::emit(HeroBought {
            id: object::uid_to_inner(&id),
            hero_id: nft_id,
            price,
            buyer,
        });

        object::delete(id);
    }

    public fun delist(_: &AdminCap, list_hero: ListHero) {
        let ListHero { id, nft, price: _, seller } = list_hero;

        transfer::public_transfer(nft, seller);
        object::delete(id);
    }

    public fun change_the_price(_: &AdminCap, list_hero: &mut ListHero, new_price: u64) {
        list_hero.price = new_price;
    }
}