// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

contract PatientRegistry {
    struct Patient {
        uint256 id;
        string name;
        uint256 age;
        string gender;
        string bloodGroup;
        string medicalHistory;
        string allergies;
        address registeredBy;
        uint256 registrationDate;
    }

    uint256 public patientCount = 0;
    mapping(uint256 => Patient) public patients;
    mapping(address => bool) public authorizedDoctors;

    address public admin;

    event PatientRegistered(
        uint256 indexed id,
        string name,
        address indexed registeredBy,
        uint256 registrationDate
    );

    modifier onlyAdmin() {
        require(msg.sender == admin, "Only admin can perform this action");
        _;
    }

    modifier onlyAuthorized() {
        require(
            authorizedDoctors[msg.sender] || msg.sender == admin,
            "Not authorized"
        );
        _;
    }

    constructor() {
        admin = msg.sender;
        authorizedDoctors[msg.sender] = true;
    }

    function registerDoctor(address _doctor) external onlyAdmin {
        authorizedDoctors[_doctor] = true;
    }

    function revokeDoctor(address _doctor) external onlyAdmin {
        authorizedDoctors[_doctor] = false;
    }

    function registerPatient(
        string memory _name,
        uint256 _age,
        string memory _gender,
        string memory _bloodGroup,
        string memory _medicalHistory,
        string memory _allergies
    ) external onlyAuthorized {
        patientCount++;
        patients[patientCount] = Patient(
            patientCount,
            _name,
            _age,
            _gender,
            _bloodGroup,
            _medicalHistory,
            _allergies,
            msg.sender,
            block.timestamp
        );

        emit PatientRegistered(
            patientCount,
            _name,
            msg.sender,
            block.timestamp
        );
    }

    function updatePatient(
        uint256 _id,
        string memory _medicalHistory,
        string memory _allergies
    ) external onlyAuthorized {
        require(_id > 0 && _id <= patientCount, "Invalid patient ID");
        patients[_id].medicalHistory = _medicalHistory;
        patients[_id].allergies = _allergies;
    }

    function getPatient(uint256 _id)
        external
        view
        returns (
            uint256,
            string memory,
            uint256,
            string memory,
            string memory,
            string memory,
            string memory,
            address,
            uint256
        )
    {
        require(_id > 0 && _id <= patientCount, "Invalid patient ID");
        Patient memory p = patients[_id];
        return (
            p.id,
            p.name,
            p.age,
            p.gender,
            p.bloodGroup,
            p.medicalHistory,
            p.allergies,
            p.registeredBy,
            p.registrationDate
        );
    }

    function getAllPatientIds() external view returns (uint256[] memory) {
        uint256[] memory ids = new uint256[](patientCount);
        for (uint256 i = 1; i <= patientCount; i++) {
            ids[i - 1] = i;
        }
        return ids;
    }
}