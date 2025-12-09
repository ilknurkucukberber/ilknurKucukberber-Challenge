#[allow(lint(self_transfer))]
module challenge::hero {
    use std::string::{String};

    public struct Hero has key, store {
        id: UID,
        name: String,
        image_url: String,
        power: u64,
    }

    public struct HeroMetadata has key {
        id: UID,
        name: String,
        image_url: String,
        power: u64,
        created_at: u64, 
    }

    public fun create_hero(name: String, image_url: String, power: u64, ctx: &mut TxContext) {
        let id = object::new(ctx);
        
        let hero = Hero {
            id,
            name,
            image_url,
            power,
        };

        transfer::public_transfer(hero, ctx.sender());

        let metadata = HeroMetadata {
            id: object::new(ctx),
            name,
            image_url,
            power,
            created_at: ctx.epoch_timestamp_ms(),
        };

        transfer::freeze_object(metadata);
    }

    // --- TESTLERİN İSTEDİĞİ OKUMA FONKSİYONLARI ---
    
    public fun hero_power(hero: &Hero): u64 {
        hero.power
    }

    public fun hero_name(hero: &Hero): String {
        hero.name
    }

    public fun hero_image_url(hero: &Hero): String {
        hero.image_url
    }
}