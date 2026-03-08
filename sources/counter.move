module counter::counter {
    public struct Counter has key {
        id: UID,
        owner: address,
        value: u64
    }

    const MAX_U64: u64 = 18446744073709551615;
    const EOverflow: u64 = 1;
    const ENotOwner: u64 = 0;

    #[spec_only]
    use prover::prover::{ensures, requires, clone};

    public fun create(ctx: &mut TxContext) {
        transfer::share_object(Counter {
            id: object::new(ctx),
            owner: ctx.sender(),
            value: 0
        })
    }

    public fun increment(counter: &mut Counter) {
        assert!(counter.value < MAX_U64, EOverflow);
        counter.value = counter.value + 1;
    }

    public fun set_value(counter: &mut Counter, value: u64, ctx: &TxContext) {
        assert!(counter.owner == ctx.sender(), ENotOwner);
        counter.value = value;
    }

    #[spec(prove)]
    fun increment_spec(counter: &mut Counter) {
        let old_counter = clone!(counter);
        
        requires(counter.value < MAX_U64); 

        increment(counter);

        ensures(counter.value == old_counter.value + 1);
        ensures(counter.owner == old_counter.owner);
        ensures(object::id_address(counter) == object::id_address(old_counter));
    }

    #[spec(prove)]
    fun set_value_spec(counter: &mut Counter, value: u64, ctx: &TxContext) {
        let old_counter = clone!(counter);

        requires(ctx.sender() == counter.owner);

        set_value(counter, value, ctx);

        ensures(counter.value == value);
        ensures(counter.owner == old_counter.owner);
        ensures(object::id_address(counter) == object::id_address(old_counter));
    }
}
