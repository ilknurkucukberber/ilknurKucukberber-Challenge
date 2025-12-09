#[allow(lint(self_transfer))]
module challenge::arena {
    use challenge::hero::{Self, Hero};
    use sui::event;

    public struct Arena has key, store {
        id: UID,
        warrior: Hero,
        owner: address,
    }

    public struct ArenaCreated has copy, drop {
        id: ID,
        warrior: ID,
        created_at: u64,
    }

    public struct ArenaCompleted has copy, drop {
        winner: ID,
        loser: ID,
        ctx: address
    }

    public fun create_arena(hero: Hero, ctx: &mut TxContext) {
        let id = object::new(ctx);
        
        event::emit(ArenaCreated {
            id: object::uid_to_inner(&id),
            warrior: object::id(&hero),
            created_at: ctx.epoch_timestamp_ms(),
        });

        let arena = Arena {
            id,
            warrior: hero,
            owner: ctx.sender(),
        };

        transfer::share_object(arena);
    }

    public fun battle(hero: Hero, arena: Arena, ctx: &mut TxContext) {
        let Arena { id, warrior, owner } = arena;

        // --- BURASI ÇOK ÖNEMLİ ---
        // Objeleri göndermeden ÖNCE ID'lerini alıyoruz.
        // Eğer bu satırlar transferden sonra olursa hata verir.
        let hero_id = object::id(&hero);
        let warrior_id = object::id(&warrior);
        let sender = ctx.sender();
        // -------------------------

        if (hero::power(&hero) > hero::power(&warrior)) {
            // Hero kazanırsa
            transfer::public_transfer(warrior, sender);
            transfer::public_transfer(hero, sender);
            
            event::emit(ArenaCompleted {
                winner: hero_id,    // Değişkeni kullanıyoruz
                loser: warrior_id,  // Değişkeni kullanıyoruz
                ctx: sender
            });
        } else {
            // Warrior kazanırsa
            transfer::public_transfer(hero, owner);
            transfer::public_transfer(warrior, owner);

            event::emit(ArenaCompleted {
                winner: warrior_id, // Değişkeni kullanıyoruz
                loser: hero_id,     // Değişkeni kullanıyoruz
                ctx: sender
            });
        };

        object::delete(id);
    }
}