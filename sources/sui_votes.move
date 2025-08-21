module sui_votes::sui_votes;

use std::string::String;
use sui::clock::Clock;

const EVoterAlreadyRegister : u64 = 1;
const EAlreadyVoted: u64 = 1;
const ENotAValidVoter: u64 = 1;

public struct Candidate has key, store{
    id: UID,
    name: String,
    votes: u64
}

public struct Election has key, store{
    id: UID,
    name: String,
    candidates: vector<ID>,
    start_time: Option<u64>,
    end_time: Option<u64>,
    registered_voters: vector<address>,
    voted_addresses: vector<address>,
}

public fun create_election(name: String, ctx: &mut TxContext){
    let election = Election{
        id: object::new(ctx),
        name,
        candidates: vector::empty<ID>(),
        start_time: option::none<u64>(),
        end_time: option::none<u64>(),
        registered_voters: vector::empty<address>(),
        voted_addresses: vector::empty<address>(),
    };

    transfer::public_share_object(election);
}

public fun register_candidate(election: &mut Election, name: String, ctx: &mut TxContext){
    let candidate = Candidate{
        id: object::new(ctx),
        name,
        votes: 0
    };
    election.candidates.push_back(*candidate.id.as_inner());
    transfer::public_share_object(candidate);
}

// public fun remove_candidate(election: &mut Election){

// }

// public fun remove_voter(){
// }

// public fun start_election(clock: &Clock){
//     // clock.timestamp_ms()

// }

// public fun end_election(){

// }

public fun register_voters(election: &mut Election, voter: address){
    // if (election.registered_voters.contains(&voter)){
    //     abort
    // };
    // assert!("election registered voters should not contain voter");
    assert!(!election.registered_voters.contains(&voter), EVoterAlreadyRegister);
    election.registered_voters.push_back(voter);
}

public fun vote(election: &mut Election, canditate: &mut Candidate, ctx: &mut TxContext){
    let voter = ctx.sender();

    assert!(election.registered_voters.contains(&voter), ENotAValidVoter);
    assert!(!election.voted_addresses.contains(&voter), EAlreadyVoted);

    let candidate_id = canditate.id.as_inner();

    let mut i = 0;
    while(i <= election.candidates.length()){
        let elect_candidate = election.candidates.borrow(i);
        
        if( elect_candidate == candidate_id){
            canditate.votes = canditate.votes + 1;
            election.voted_addresses.push_back(voter);
            break
        };
        i = i + 1;
    }
}

public fun get_total_registered_voters(election: &Election) : u64{
    election.registered_voters.length()
}

public fun get_total_votes(election: &Election): u64{
    election.voted_addresses.length()
}

// registered_voters = ["voter a", "voter b", "voter c"]
// voted_address = ["voter a"]
// candidates = ["Tinubu ", "Atiku", "Obi"]

